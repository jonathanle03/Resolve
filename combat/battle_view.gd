class_name BattleView
extends Node2D


signal skill_chosen(skill: Skill)
signal target_chosen(target: Combatant)
signal cancel
signal continue_to_overworld


enum Motion {
	UP,
	DOWN,
	ARC
}
enum Menu {
	NONE,
	MAIN,
	SKILLS,
	TARGETING
}


const COMBATANT := preload("uid://s15n5wdul107")
const BATTLE_BUTTON := preload("uid://lmeawgpaf568")


@export var attack_sound: SoundDef
@export var heal_sound: SoundDef
@export var buff_sound: SoundDef
@export var debuff_sound: SoundDef
@export var death_sound: SoundDef


var _combatant_node_map: Dictionary[Combatant, CombatantView] = {}
var _ally_markers: Array[Marker2D]
var _enemy_markers: Array[Marker2D]
var _targets: Array[Combatant]
var _current_target_idx := 0
var _prev_target: Combatant
var _menu_state := Menu.NONE
var _menu_combatant: Combatant


@onready var _menu_container: VBoxContainer = %MenuContainer
@onready var _skill_description_label: Label = %SkillDescriptionLabel
@onready var _victory_screen: Control = %VictoryScreen
@onready var _continue_button: SoundButton = %ContinueButton
@onready var _enemy_1_marker: Marker2D = %Enemy1Marker
@onready var _enemy_2_marker: Marker2D = %Enemy2Marker
@onready var _enemy_3_marker: Marker2D = %Enemy3Marker
@onready var _ally_1_marker: Marker2D = %Ally1Marker
@onready var _ally_2_marker: Marker2D = %Ally2Marker
@onready var _ally_3_marker: Marker2D = %Ally3Marker


func _ready() -> void:
	_ally_markers = [_ally_1_marker, _ally_2_marker, _ally_3_marker]
	_enemy_markers = [_enemy_1_marker, _enemy_2_marker, _enemy_3_marker]
	_continue_button.pressed.connect(continue_to_overworld.emit)


func _unhandled_input(event: InputEvent) -> void:
	if _menu_state == Menu.TARGETING:
		if event.is_action_pressed("ui_up") and not event.is_echo():
			_target_up()
		if event.is_action_pressed("ui_down") and not event.is_echo():
			_target_down()
		if event.is_action_pressed("ui_accept") and not event.is_echo():
			_choose_target()

	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		match _menu_state:
			Menu.SKILLS:
				_cancel_skill()
			Menu.TARGETING:
				_cancel_targeting()
			_:
				pass


func setup(allies: Array[Combatant], enemies: Array[Combatant]) -> void:
	_create_team_nodes(allies, _ally_markers, true)
	_create_team_nodes(enemies, _enemy_markers)


func present(results: Array[Result]) -> void:
	for result in results:
		var source := result.source
		var target := result.target

		match result.kind:
			Result.ResultKind.DAMAGE:
				if source:
					await _combatant_node_map[source].attack_animation()
					AudioManager.play_audio(attack_sound)

				_combatant_node_map[target].attacked_animation()
				_combatant_node_map[target].set_health(result.health_after)
				await _combatant_node_map[target].create_floating_text("%.1f" % result.amount,
						Color.RED, Motion.UP)

			Result.ResultKind.HEAL:
				_combatant_node_map[target].healed_animation()
				_combatant_node_map[target].set_health(result.health_after)
				AudioManager.play_audio(heal_sound)
				await _combatant_node_map[target].create_floating_text("%.1f" % result.amount,
						Color.GREEN, Motion.UP)

			Result.ResultKind.STATUS_APPLIED:
				var color: Color
				var motion: Motion
				var sound: SoundDef

				if result.status.category == StatusEffect.Category.BUFF:
					color = Color.ORANGE
					motion = Motion.UP
					sound = buff_sound
				elif result.status.category == StatusEffect.Category.DEBUFF:
					color = Color.NAVY_BLUE
					motion = Motion.DOWN
					sound = debuff_sound
				else:
					color = Color.GRAY
					motion = Motion.ARC
					sound = debuff_sound # Change when more than one neutral status is in the game

				_combatant_node_map[target].applied_status_animation(color)
				AudioManager.play_audio(sound)
				await _combatant_node_map[target].create_floating_icon(result.status.icon, motion)

			Result.ResultKind.DEATH:
				AudioManager.play_audio(death_sound)
				await _combatant_node_map[target].death_animation()

			Result.ResultKind.MANA_CHANGED:
				_combatant_node_map[target].set_mana(result.mana_after)

			_:
				push_error("Unknown result type to be presented")


func show_battle_menu(combatant: Combatant) -> void:
	_menu_state = Menu.MAIN

	var attack_button: BattleButton = BATTLE_BUTTON.instantiate()
	_menu_container.add_child(attack_button)
	attack_button.focus_button()

	attack_button.set_labels("Attack", "")
	attack_button.set_pressed_binding(skill_chosen.emit.bind(combatant.basic_attack))

	var skills_button: BattleButton = BATTLE_BUTTON.instantiate()
	_menu_container.add_child(skills_button)

	skills_button.set_labels("Skills", "")
	skills_button.set_pressed_binding(
		func() -> void:
			hide_battle_menu()
			_show_skill_menu(combatant)
	)

	attack_button.assign_top_neighbor(skills_button)
	skills_button.assign_bottom_neighbor(attack_button)

	_menu_container.visible = true


func hide_battle_menu() -> void:
	_menu_state = Menu.NONE
	for button in _menu_container.get_children():
		_menu_container.remove_child(button)
		button.queue_free()
	_menu_container.visible = false
	_skill_description_label.visible = false


func show_targeting_menu(valid_targets: Array[Combatant]) -> void:
	_menu_state = Menu.TARGETING

	_targets = valid_targets
	assert(_targets.size() > 0, "No targets")

	_current_target_idx = _targets.find(_prev_target)
	if _current_target_idx < 0:
		_current_target_idx = 0
	_select_current_target()

	for target in valid_targets:
		_combatant_node_map[target].enable_click()

	var back_button: BattleButton = BATTLE_BUTTON.instantiate()
	_menu_container.add_child(back_button)

	back_button.set_labels("Back", "")
	back_button.set_pressed_binding(_cancel_targeting)
	back_button.silence_button()

	_menu_container.visible = true


func hide_targeting_menu() -> void:
	for node in _combatant_node_map.values() as Array[CombatantView]:
		node.deselect_combatant()
		node.disable_click()
	hide_battle_menu()


func show_victory_screen() -> void:
	_victory_screen.visible = true
	_continue_button.focus_silently()


func hide_victory_screen() -> void:
	_victory_screen.visible = false


func _create_team_nodes(team: Array[Combatant], markers: Array[Marker2D],
		mirrored: bool = false) -> void:
	for i in range(len(team)):
		var combatant := team[i]
		var combatant_node: CombatantView = COMBATANT.instantiate()
		add_child(combatant_node)
		_combatant_node_map[combatant] = combatant_node

		combatant_node.initialize_bars(combatant.max_health, combatant.current_health,
				combatant.max_mana, combatant.current_mana)
		combatant_node.position = markers[i].position

		combatant_node.set_sprites(combatant.sprites)
		if mirrored:
			combatant_node.mirror()

		combatant_node.target_node_chosen.connect(
			func() -> void:
				var found_idx := _targets.find(combatant)
				if found_idx < 0:
					return

				_current_target_idx = found_idx
				_choose_target()
		)
		combatant_node.target_node_hovered.connect(
			func() -> void:
				if _menu_state != Menu.TARGETING:
					return

				var found_idx := _targets.find(combatant)
				if found_idx < 0:
					return

				_current_target_idx = found_idx
				_select_current_target()
				AudioManager.play_audio(AudioManager.HOVER_SOUND)
		)


func _show_skill_menu(combatant: Combatant) -> void:
	_menu_combatant = combatant
	_menu_state = Menu.SKILLS

	var skills := combatant.skills
	var first_button: BattleButton = null

	for skill in skills:
		assert(skill.description != "", "Missing skill description")

		var skill_button: BattleButton = BATTLE_BUTTON.instantiate()
		_menu_container.add_child(skill_button)

		skill_button.set_labels(skill.name, "%.1f" % skill.mana_cost)
		skill_button.set_pressed_binding(skill_chosen.emit.bind(skill))
		skill_button.set_hovered_binding(_update_skill_tooltip.bind(skill))

		if combatant.current_mana < skill.mana_cost:
			skill_button.disable_button()

		if not first_button and not skill_button.is_disabled():
			first_button = skill_button
			_skill_description_label.text = skill.description

	var back_button: BattleButton = BATTLE_BUTTON.instantiate()
	_menu_container.add_child(back_button)

	back_button.set_labels("Back", "")
	back_button.set_pressed_binding(_cancel_skill)
	back_button.set_hovered_binding(_update_skill_tooltip.bind(null))
	back_button.silence_button()

	if not first_button:
		first_button = back_button
	first_button.focus_button()

	if first_button != back_button:
		first_button.assign_top_neighbor(back_button)
		back_button.assign_bottom_neighbor(first_button)

	_menu_container.visible = true
	_skill_description_label.visible = true


func _target_up() -> void:
	_current_target_idx += 1
	if _current_target_idx > _targets.size() - 1:
		_current_target_idx = 0
	_select_current_target()
	AudioManager.play_audio(AudioManager.HOVER_SOUND)


func _target_down() -> void:
	_current_target_idx -= 1
	if _current_target_idx < 0:
		_current_target_idx = _targets.size() - 1
	_select_current_target()
	AudioManager.play_audio(AudioManager.HOVER_SOUND)


func _choose_target() -> void:
	_prev_target = _targets[_current_target_idx]
	target_chosen.emit(_targets[_current_target_idx])
	AudioManager.play_audio(AudioManager.CONFIRM_SOUND)


func _select_current_target() -> void:
	for target in _targets:
		_combatant_node_map[target].deselect_combatant()
	_combatant_node_map[_targets[_current_target_idx]].select_combatant()


func _cancel_targeting() -> void:
	AudioManager.play_audio(AudioManager.DECLINE_SOUND)
	hide_targeting_menu()
	cancel.emit()


func _cancel_skill() -> void:
	AudioManager.play_audio(AudioManager.DECLINE_SOUND)
	hide_battle_menu()
	show_battle_menu(_menu_combatant)


func _update_skill_tooltip(skill: Skill) -> void:
	if not skill:
		_skill_description_label.text = ""
	else:
		_skill_description_label.text = skill.description
