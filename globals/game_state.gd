extends Node


## Shared state between scenes and entry points that start a new game or battle


const OVERWORLD_SCENE := "uid://br1ry85r6s0ql"
const BATTLE_SCENE := "uid://dsh8y6ogu1sfl"
const TITLE_SCENE := "uid://dix75hobg1j0r"
const GAME_OVER_SCENE := "uid://chn2oyk85qt5m"
const PARTY_MEMBER_DEF := preload("uid://c4pn2wleqr1c1")


## Stores the previous overworld position when changing between scenes so the player
## can be placed in the same spot. Set in [code]start_battle[/code] and is read by
## the overworld if returning from battle.
var overworld_position: Vector2
## Contains ally combatant data, including base stats and current health and mana.
## Built when starting a new game. Current health and mana are written back only on
## battle victory to allow retries to reuse the same party member data.
var party_members: Array[PartyMember]
## Contains enemy combatant, battle music, and battle outcome data for the next battle.[br][br]
##
## Set in [code]start_battle[/code], allowing the overworld to display the victory
## dialogue and change scenes when not null. Is cleared after displaying the victory
## dialogue and changing scenes as well as when starting a new game. Is not cleared
## on battle defeat, allowing retries to reuse the same encounter data.
var encounter: Encounter
## If returning from battle, places the player at their previous overworld position.
## Set in battle after continuing from a victory and is cleared in the overworld.
var returning_from_battle: bool


## Clears the encounter, resets returning_from_battle, builds a fresh party, and transitions
## to the overworld.[br][br]
##
## Returns immediately if a transition is active.
func start_new_game() -> void:
	if TransitionLayer.is_active:
		return

	encounter = null
	returning_from_battle = false
	_initialize_party()
	TransitionLayer.load_next_scene_from_file(OVERWORLD_SCENE)

## Stores the player's overworld position and the encounter, plays the encounter sound,
## and transitions to the battle scene.[br][br]
##
## If a transition is active, returns immediately so there's no sound effect or state
## change.
func start_battle(prev_position: Vector2, new_encounter: Encounter) -> void:
	if TransitionLayer.is_active:
		return

	overworld_position = prev_position
	encounter = new_encounter
	AudioManager.play_audio(AudioManager.ENCOUNTER_SOUND)
	TransitionLayer.load_next_scene_from_file(BATTLE_SCENE)


## Fully restores each party member's health and mana.[br][br]
##
## Plays the heal sound, so callers shouldn't.
func full_heal_party() -> void:
	for party_member in party_members:
		party_member.full_heal()
	AudioManager.play_audio(AudioManager.HEAL_SOUND)


func _initialize_party() -> void:
	var party_member := PartyMember.new()
	party_member.combatant_def = PARTY_MEMBER_DEF
	party_member.current_health = party_member.combatant_def.max_health
	party_member.current_mana = party_member.combatant_def.max_mana
	party_members = [party_member]
