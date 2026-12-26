class_name StatusEffect
extends Resource


enum Category {
	NEUTRAL,
	BUFF,
	DEBUFF
}


@export var name: String
## The duration of the StatusEffect.[br][br]
##
## Counts down at the end of the afflicted target's turn. This means that a self
## status effect will count down immediately when the turn ends, so a 3 turn self
## buff lasts 2 succeeding turns. A duration of 0 means the status effect expires
## after the first tick. A negative duration causes the StatusEffect to never expire.
@export var duration: int
@export var category: Category
@export var icon: Texture2D
## Effects that occur when the status effect is initially applied.
@export var on_apply_effects: Array[Effect]
## Effects that occur when the status effect is removed or expires.
@export var on_remove_effects: Array[Effect]
## Effects that occur when the target combatant's turn starts.
@export var on_turn_start_effects: Array[Effect]
## Effects that occur when the target combatant's turn ends.
@export var on_turn_end_effects: Array[Effect]


func on_apply(target: Combatant) -> Array[Result]:
	var arr: Array[Result] = []
	for effect in on_apply_effects:
		arr.append_array(effect.apply(null, target))
	return arr


func on_remove(target: Combatant) -> Array[Result]:
	var arr: Array[Result] = []
	for effect in on_remove_effects:
		arr.append_array(effect.apply(null, target))
	return arr


func on_turn_start(target: Combatant) -> Array[Result]:
	var arr: Array[Result] = []
	for effect in on_turn_start_effects:
		arr.append_array(effect.apply(null, target))
	return arr


func on_turn_end(target: Combatant) -> Array[Result]:
	var arr: Array[Result] = []
	for effect in on_turn_end_effects:
		arr.append_array(effect.apply(null, target))
	return arr

## Returns a new StatusEffect whose duration can be counted down separately.[br][br]
##
## When calling clone, each cloned StatusEffect gets its own copy of the primitive
## types and shares the arrays of Effects. Since each Effect is completely stateless,
## it's fine to share the same Effects for every StatusEffect. Cloning in this manner
## allows creating multiple instances of the same status while still having separate
## durations that can be mutated in [code]Resolution.resolve[/code]. Without this,
## counting down the duration of the single shared copy of a StatusEffect would affect
## all combatants using it.
func clone() -> StatusEffect:
	return duplicate()
