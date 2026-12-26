extends Node2D


## Coordinates combat resolution and presentation via a state machine.[br][br]
##
## _advance traverses through states until it requires player input such as selecting
## an action or target, or on battle victory or defeat. VICTORY is a blocking state
## because the while true loop would never end and the game would freeze. _advance
## is reentered when the _on_skill_chosen, _on_target_chosen, and _on_cancel view
## signal handlers call it again.[br][br]
##
## Both PRESENT_TURN_START and PRESENT set the state to DEFEAT if the entire player
## team is dead and VICTORY if the entire enemy team is dead. If neither team is dead,
## PRESENT sets the state to RESOLVE_TURN_START. If neither team is dead, PRESENT_TURN_START
## sets the state to RESOLVE_TURN_START if the current combatant is killed and SELECT_ACTION
## if the current combatant is alive. If both teams are dead, the PRESENT states will
## prioritize setting the state to DEFEAT.[br][br]
##
## Combatants are built based on PartyMember and CombatantDef data located inside
## GameState. Current health and mana are only written back on victory, so retrying
## a battle uses the same health and mana as when the player initially entered combat.


enum BattleStates {
	START,
	RESOLVE_TURN_START,
	PRESENT_TURN_START,
	SELECT_ACTION,
	SELECT_TARGET,
	RESOLVE,
	PRESENT,
	VICTORY,
	DEFEAT
}


const BLOCKING_STATES := [BattleStates.VICTORY]


@export var victory_music: AudioStream


var _state := BattleStates.START
var _current_combatant: Combatant
var _is_player_turn: bool
var _chosen_skill: Skill
var _chosen_targets: Array[Combatant]
var _ally_team: Array[Combatant]
var _enemy_team: Array[Combatant]
var _turn_order: Array[Combatant]
var _party_member_map: Dictionary[PartyMember, Combatant]


@onready var _battle_view: BattleView = %BattleView


func _ready() -> void:
	_advance()


func _advance() -> void:
	var actions: Array[Action]
	var results: Array[Result]

	while true:
		match _state:
			BattleStates.START:
				await _battle_start()
				_state = BattleStates.RESOLVE_TURN_START

			BattleStates.RESOLVE_TURN_START:
				_set_next_combatant()
				results = Resolution.resolve_turn_start(_current_combatant)
				_state = BattleStates.PRESENT_TURN_START

			BattleStates.PRESENT_TURN_START:
				_state = await _present_and_check_battle_outcome(results,
						BattleStates.SELECT_ACTION)

			BattleStates.SELECT_ACTION:
				if _is_player_turn and _chosen_skill == null:
					_battle_view.show_battle_menu(_current_combatant)
					break

				# Enemy randomly chooses a skill or basic attack
				if not _is_player_turn:
					var valid_skills: Array[Skill] = [_current_combatant.basic_attack]
					for skill in _current_combatant.skills:
						if _current_combatant.current_mana >= skill.mana_cost:
							valid_skills.append(skill)
					_chosen_skill = valid_skills.pick_random()

				_state = BattleStates.SELECT_TARGET

			BattleStates.SELECT_TARGET:
				if not _is_player_turn:
					var valid_targets := _get_targets(_chosen_skill, _current_combatant,
							_ally_team)
					if _chosen_skill.target_type == Skill.TargetType.SELF:
						_chosen_targets = valid_targets
					elif _chosen_skill.target_type == Skill.TargetType.ENEMY:
						_chosen_targets = [valid_targets.pick_random()]
				elif _chosen_targets.is_empty():
					var valid_targets := _get_targets(_chosen_skill, _current_combatant,
							_enemy_team)
					_battle_view.show_targeting_menu(valid_targets)
					break

				actions = _create_actions(_chosen_skill, _current_combatant, _chosen_targets)
				_chosen_skill = null
				_chosen_targets = []
				_state = BattleStates.RESOLVE

			BattleStates.RESOLVE:
				results = Resolution.resolve(actions)
				_state = BattleStates.PRESENT

			BattleStates.PRESENT:
				_state = await _present_and_check_battle_outcome(results,
						BattleStates.RESOLVE_TURN_START)

			BattleStates.VICTORY:
				pass

			BattleStates.DEFEAT:
				TransitionLayer.load_next_scene_from_file(GameState.GAME_OVER_SCENE)
				break

		if _state in BLOCKING_STATES:
			break


func _battle_start() -> void:
	assert(GameState.party_members.size() <= 3, "More than 3 party members")
	for party_member in GameState.party_members:
		var ally_combatant := party_member.build_combatant()
		_ally_team.append(ally_combatant)
		_party_member_map[party_member] = ally_combatant

	assert(GameState.encounter, "No encounter set")
	assert(GameState.encounter.enemies.size() <= 3, "More than 3 enemies")
	for enemy in GameState.encounter.enemies:
		var enemy_combatant := enemy.build_combatant()
		_enemy_team.append(enemy_combatant)

	_turn_order.append_array(_ally_team)
	_turn_order.append_array(_enemy_team)

	_battle_view.setup(_ally_team, _enemy_team)

	_battle_view.skill_chosen.connect(_on_skill_chosen)
	_battle_view.target_chosen.connect(_on_target_chosen)
	_battle_view.cancel.connect(_on_cancel)
	_battle_view.continue_to_overworld.connect(_on_continue_to_overworld)

	assert(GameState.encounter.music, "No music set in encounter")
	AudioManager.play_music(GameState.encounter.music)

	if TransitionLayer.is_active:
		await TransitionLayer.finished


func _create_actions(skill: Skill, source: Combatant, targets: Array[Combatant]) -> Array[Action]:
	var actions: Array[Action] = []

	# Update when a skill can produce multiple actions
	var action := Action.new()
	action.source = source
	action.targets = targets
	action.mana_cost = skill.mana_cost
	action.effects = skill.effects
	actions.append(action)

	return actions


func _present_and_check_battle_outcome(results: Array[Result],
		next_state: BattleStates) -> BattleStates:
	await _present(results)

	if _is_team_dead(_ally_team):
		return BattleStates.DEFEAT
	if _is_team_dead(_enemy_team):
		_battle_view.show_victory_screen()
		AudioManager.play_music(victory_music)
		return BattleStates.VICTORY
	if _current_combatant.is_dead:
		return BattleStates.RESOLVE_TURN_START
	return next_state


func _present(results: Array[Result]) -> void:
	if OS.is_debug_build():
		for result in results:
			if result.source:
				match (result.kind):
					Result.ResultKind.DAMAGE:
						print("%s attacks %s for %.1f damage." % [result.source.name,
								result.target.name, result.amount])
					Result.ResultKind.HEAL:
						print("%s heals %s for %.1f health." % [result.source.name,
								result.target.name, result.amount])
					Result.ResultKind.STATUS_APPLIED:
						print("%s applies %s to %s." % [result.source.name, result.status.name,
								result.target.name])
			else:
				match (result.kind):
					Result.ResultKind.DAMAGE:
						print("%s takes %.1f damage." % [result.target.name, result.amount])
					Result.ResultKind.HEAL:
						print("%s heals for %.1f health." % [result.target.name, result.amount])
					Result.ResultKind.STATUS_APPLIED:
						print("%s is applied to %s." % [result.status.name, result.target.name])
					Result.ResultKind.DEATH:
						print("%s died." % [result.target.name])

		print()

	await _battle_view.present(results)


func _is_team_dead(team: Array[Combatant]) -> bool:
	var res := true
	for combatant in team:
		if not combatant.is_dead:
			res = false
			break
	return res


func _set_next_combatant() -> void:
	if _current_combatant:
		_turn_order.pop_front()
		_turn_order.append(_current_combatant)
	_current_combatant = _turn_order[0]

	while _current_combatant.is_dead:
		_turn_order.pop_front()
		_turn_order.append(_current_combatant)
		_current_combatant = _turn_order[0]
	_is_player_turn = _current_combatant in _ally_team


func _get_targets(skill: Skill, source: Combatant, opponents: Array[Combatant]) -> Array[Combatant]:
	var valid_targets: Array[Combatant]
	match skill.target_type:
		Skill.TargetType.SELF:
			valid_targets = [source]
		Skill.TargetType.ENEMY:
			for opponent in opponents:
				if not opponent.is_dead:
					valid_targets.append(opponent)
		_:
			push_error("Invalid target type")
	return valid_targets


func _on_skill_chosen(skill: Skill) -> void:
	if _state != BattleStates.SELECT_ACTION:
		return
	_battle_view.hide_battle_menu()
	_chosen_skill = skill
	_advance()


func _on_target_chosen(target: Combatant) -> void:
	if _state != BattleStates.SELECT_TARGET:
		return
	_battle_view.hide_targeting_menu()
	_chosen_targets = [target]
	_advance()


func _on_cancel() -> void:
	if _state != BattleStates.SELECT_TARGET:
		return

	_chosen_skill = null
	_state = BattleStates.SELECT_ACTION
	_advance()


func _on_continue_to_overworld() -> void:
	_battle_view.hide_victory_screen()
	for party_member in GameState.party_members:
		party_member.current_health = _party_member_map[party_member].current_health
		party_member.current_mana = _party_member_map[party_member].current_mana
	GameState.returning_from_battle = true
	TransitionLayer.load_next_scene_from_file(GameState.OVERWORLD_SCENE)
