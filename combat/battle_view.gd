class_name BattleView
extends Node2D


signal skill_chosen(skill: Skill)
signal target_chosen(target: Combatant)
signal cancel
signal continue_to_overworld


enum Motion { UP, DOWN, ARC }
enum Menu { NONE, MAIN, SKILLS, TARGETING }


@onready var _v_box_container: VBoxContainer = %VBoxContainer
@onready var _victory_screen: Control = %VictoryScreen
@onready var _continue_button: Button = %ContinueButton


@onready var _enemy_1_marker: Marker2D = %Enemy1Marker
@onready var _enemy_2_marker: Marker2D = %Enemy2Marker
@onready var _enemy_3_marker: Marker2D = %Enemy3Marker
@onready var _ally_1_marker: Marker2D = %Ally1Marker
@onready var _ally_2_marker: Marker2D = %Ally2Marker
@onready var _ally_3_marker: Marker2D = %Ally3Marker


const COMBATANT := preload("uid://s15n5wdul107")
const BATTLE_BUTTON := preload("uid://lmeawgpaf568")


var combatant_node_map: Dictionary[Combatant, CombatantView] = {}
var ally_markers: Array[Marker2D]
var enemy_markers: Array[Marker2D]
var targets: Array[Combatant]
var current_target_idx := 0
var menu_state := Menu.NONE
var menu_combatant: Combatant


func _ready() -> void:
	ally_markers = [_ally_1_marker, _ally_2_marker, _ally_3_marker]
	enemy_markers = [_enemy_1_marker, _enemy_2_marker, _enemy_3_marker]
	_continue_button.pressed.connect(continue_to_overworld.emit)
	_continue_button.mouse_entered.connect(_on_mouse_entered)
	_continue_button.focus_entered.connect(_on_mouse_entered)


func _unhandled_input(event: InputEvent) -> void:
	if menu_state == Menu.TARGETING:
		if event.is_action_pressed("ui_up") and not event.is_echo():
			target_up()
		if event.is_action_pressed("ui_down") and not event.is_echo():
			target_down()
		if event.is_action_pressed("ui_accept") and not event.is_echo():
			choose_target()
	
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		match menu_state:
			Menu.SKILLS:
				cancel_skill()
			Menu.TARGETING:
				cancel_targeting()
			_:
				pass


func setup(allies: Array[Combatant], enemies: Array[Combatant]) -> void:
	create_team_nodes(allies, ally_markers, true)
	create_team_nodes(enemies, enemy_markers)


func create_team_nodes(team: Array[Combatant], markers: Array[Marker2D], mirrored: bool = false) -> void:
	for i in range(len(team)):
		var combatant := team[i]
		var combatant_node: CombatantView = COMBATANT.instantiate()
		add_child(combatant_node)
		combatant_node_map[combatant] = combatant_node
		
		combatant_node.initialize_bars(combatant.max_health, combatant.current_health, combatant.max_mana, combatant.current_mana)
		combatant_node.position = markers[i].position
		
		combatant_node.set_sprites(combatant.sprites)
		if mirrored:
			combatant_node.mirror()
		
		combatant_node.target_node_chosen.connect(
			func(_target_node: CombatantView) -> void:
				target_chosen.emit(combatant)
		)
		combatant_node.target_node_hovered.connect(
			func(_target_node: CombatantView) -> void:
				if menu_state != Menu.TARGETING:
					return
				
				var found_idx := targets.find(combatant)
				if found_idx < 0:
					return
				
				current_target_idx = found_idx
				select_current_target()
		)


func present(results: Array[Result]) -> void:
	for result in results:
		var source := result.source
		var target := result.target
		
		match result.kind:
			Result.ResultKind.DAMAGE:
				if source:
					await combatant_node_map[source].attack_animation()
					AudioManager.play_audio(load("uid://chspssugwh6bj"), &"SFX", -9.0)
				
				combatant_node_map[target].attacked_animation()
				combatant_node_map[target].set_health(result.health_after)
				await combatant_node_map[target].create_floating_text("%.1f" % result.amount, Color.RED, Motion.UP)
				
			Result.ResultKind.HEAL:
				combatant_node_map[target].healed_animation()
				combatant_node_map[target].set_health(result.health_after)
				AudioManager.play_audio(load("uid://duieuee1j7jup"), &"SFX", -15.0)
				await combatant_node_map[target].create_floating_text("%.1f" % result.amount, Color.GREEN, Motion.UP)
				
			Result.ResultKind.STATUS_APPLIED:
				var text: String
				var color: Color
				var motion: Motion
				var sound: AudioStream
				
				if result.status.category == StatusEffect.Category.BUFF:
					text = "▲"
					color = Color.ORANGE
					motion = Motion.UP
					sound = load("uid://cx8dtq6mql8ds")
				elif result.status.category == StatusEffect.Category.DEBUFF:
					text = "▼"
					color = Color.NAVY_BLUE
					motion = Motion.DOWN
					sound = load("uid://7uk12h6e0wyp")
				else:
					text = "■"
					color = Color.GRAY
					motion = Motion.ARC
					sound = load("uid://7uk12h6e0wyp") # Change when more than one neutral status is in the game
				
				combatant_node_map[target].applied_status_animation(color)
				AudioManager.play_audio(sound, &"SFX", -15.0)
				await combatant_node_map[target].create_floating_text(text, color, motion)
			
			Result.ResultKind.DEATH:
				AudioManager.play_audio(load("uid://b8ou32skxran7"), &"SFX", -6.0)
				await combatant_node_map[target].death_animation()
			
			Result.ResultKind.MANA_CHANGED:
				combatant_node_map[target].set_mana(result.mana_after)
			
			_:
				push_error("Unknown result type to be presented")


func show_battle_menu(combatant: Combatant) -> void:
	menu_state = Menu.MAIN
	
	var attack_button: BattleButton = BATTLE_BUTTON.instantiate()
	_v_box_container.add_child(attack_button)
	attack_button.focus_button()
	
	attack_button.set_labels("Attack", "")
	attack_button.set_binding(skill_chosen.emit.bind(combatant.basic_attack))
	
	var skills_button: BattleButton = BATTLE_BUTTON.instantiate()
	_v_box_container.add_child(skills_button)
	
	skills_button.set_labels("Skills", "")
	skills_button.set_binding(
		func():
			hide_battle_menu()
			show_skill_menu(combatant)
	)
	
	_v_box_container.visible = true


func show_skill_menu(combatant: Combatant) -> void:
	menu_combatant = combatant
	menu_state = Menu.SKILLS
	
	var skills := combatant.skills
	var first_button: BattleButton = null
	
	for skill in skills:
		var skill_button: BattleButton = BATTLE_BUTTON.instantiate()
		_v_box_container.add_child(skill_button)
		
		skill_button.set_labels(skill.name, "%.1f" % skill.mana_cost)
		skill_button.set_binding(skill_chosen.emit.bind(skill))
		
		if combatant.current_mana < skill.mana_cost:
			skill_button.disable_button()
		
		if not first_button and not skill_button.is_disabled():
			first_button = skill_button
	
	var back_button: BattleButton = BATTLE_BUTTON.instantiate()
	_v_box_container.add_child(back_button)
	
	back_button.set_labels("Back", "")
	back_button.set_binding(cancel_skill)
	
	if not first_button:
		first_button = back_button
	first_button.focus_button()
	
	_v_box_container.visible = true


func hide_battle_menu() -> void:
	menu_state = Menu.NONE
	for button in _v_box_container.get_children():
		_v_box_container.remove_child(button)
		button.queue_free()
	_v_box_container.visible = false


func show_targeting_menu(skill: Skill, source: Combatant, valid_targets: Array[Combatant]) -> void:
	menu_state = Menu.TARGETING
	
	targets = valid_targets
	if targets.size() > 0:
		current_target_idx = 0
		select_current_target()
	
	for target in valid_targets:
		combatant_node_map[target].enable_click()
	
	var back_button: BattleButton = BATTLE_BUTTON.instantiate()
	_v_box_container.add_child(back_button)
	
	back_button.set_labels("Back", "")
	back_button.set_binding(cancel_targeting)
	
	_v_box_container.visible = true


func hide_targeting_menu() -> void:
	for node in combatant_node_map.values() as Array[CombatantView]:
		node.deselect_combatant()
		node.disable_click()
	hide_battle_menu()


func target_up() -> void:
	current_target_idx += 1
	if current_target_idx > targets.size() - 1:
		current_target_idx = 0
	select_current_target()


func target_down() -> void:
	current_target_idx -= 1
	if current_target_idx < 0:
		current_target_idx = targets.size() - 1
	select_current_target()


func choose_target() -> void:
	target_chosen.emit(targets[current_target_idx])


func select_current_target() -> void:
	for target in targets:
		combatant_node_map[target].deselect_combatant()
	combatant_node_map[targets[current_target_idx]].select_combatant()
	AudioManager.play_audio(load("uid://c8ltryiqtxybg"), &"SFX", -6.0)


func show_victory_screen() -> void:
	_victory_screen.visible = true
	_continue_button.grab_focus.call_deferred()


func hide_victory_screen() -> void:
	_victory_screen.visible = false


func cancel_targeting() -> void:
	hide_targeting_menu()
	cancel.emit()


func cancel_skill() -> void:
	hide_battle_menu()
	show_battle_menu(menu_combatant)


func _on_mouse_entered() -> void:
	AudioManager.play_audio(load("uid://c8ltryiqtxybg"), &"SFX", -6.0)
