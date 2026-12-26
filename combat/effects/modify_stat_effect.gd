class_name ModifyStatEffect
extends Effect


@export var stat: Combatant.Stat = Combatant.Stat.ATTACK
## Adds the amount to the given stat. It is not undone automatically, so an opposite
## version with a negative amount should be created and added to a status effect's
## on_remove_effects array.
@export var amount: float = 0.0


func apply(_source: Combatant, target: Combatant) -> Array[Result]:
	match stat:
		Combatant.Stat.ATTACK:
			target.attack += amount
		_:
			push_error("Invalid stat attempted to be modified")

	return []
