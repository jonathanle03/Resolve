class_name DamageEffect
extends Effect


## The flat amount of damage done by the effect.
@export var amount: float = 0.0
## Determines how much the source's attack is accounted for in the damage effect.
## Damage = amount + ratio x source's attack. Status effects ignore the ratio field.
@export var ratio: float = 0.0


func apply(source: Combatant, target: Combatant) -> Array[Result]:
	var res := Result.new()

	if ratio and not source:
		push_error("No source combatant for ratio to derive stats from")

	var damage := amount + ratio * source.attack if source else amount
	var damage_dealt := target.take_damage(damage)

	res.source = source
	res.target = target
	res.kind = Result.ResultKind.DAMAGE
	res.amount = damage_dealt
	res.health_after = target.current_health

	return [res]
