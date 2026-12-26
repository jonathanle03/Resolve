class_name Combatant
extends RefCounted


enum Stat {
	ATTACK
}

## Current health never exceeds max health. Changing max health will reapply the cap.
var max_health: float:
	set(value):
		max_health = maxf(0.0, value)
		# Sets the current health to fire the cap with the modified max health.
		self.current_health = current_health
## Only capped above max_health, not below 0.0 because negative health is used to display
## the full damage dealt, including overkill, by an attack in [code]take_damage[/code].
var current_health: float:
	set(value):
		current_health = minf(value, max_health)
		is_dead = current_health <= 0.0
var max_mana: float:
	set(value):
		max_mana = maxf(0.0, value)
		self.current_mana = current_mana
var current_mana: float:
	set(value):
		current_mana = minf(value, max_mana)

var name: String
var attack: float
var basic_attack: Skill
var skills: Array[Skill]
var sprites: SpriteFrames
var status_effects: Array[StatusEffect]
## States whether the combatant is dead or not. Is derived by current health and should
## not be set elsewhere.
var is_dead: bool


func _init(combatant_name: String, combatant_max_health: float, combatant_max_mana: float,
		combatant_attack: float, combatant_sprites: SpriteFrames) -> void:
	name = combatant_name
	# Set max health and mana before their respective current values to prevent capping at 0.0
	max_health = combatant_max_health
	current_health = max_health
	max_mana = combatant_max_mana
	current_mana = max_mana
	attack = combatant_attack
	sprites = combatant_sprites
	status_effects = []


func take_damage(amount: float) -> float:
	var prev_health := current_health
	current_health -= amount
	return prev_health - current_health


func heal_health(amount: float) -> float:
	var prev_health := current_health
	current_health += amount
	return current_health - prev_health
