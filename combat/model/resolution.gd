class_name Resolution
extends RefCounted


static func resolve_turn_start(combatant: Combatant) -> Array[Result]:
	var results: Array[Result] = []

	for status in combatant.status_effects:
		results.append_array(status.on_turn_start(combatant))

	if combatant.is_dead:
		results.append(_death_result(combatant))

	return results

## Calculates and executes the results of a given array of actions.[br][br]
##
## For each action, removes the mana required to use said action, applies effects
## of said action to each target, checks if a target is killed, activates on turn
## end status effects, ticks down the duration of the current combatant's status effects
## (unless they have a negative duration, which doesn't expire), removes expired status
## effects, and checks if the current combatant is killed.[br][br]
##
## The mana removal, health changes, and status effect updates occur immediately.
## The results are later displayed in order, so the ordering matters. A target only
## gets a death result if it was alive before the action and are created once on the
## killing blow. Self applied status effects always tick down on the same turn, so
## a self applied 3 turn buff really only lasts for 2 turns after.
static func resolve(actions: Array[Action]) -> Array[Result]:
	var results: Array[Result] = []

	for action in actions:
		if action.source.is_dead:
			continue

		# Remove Mana
		if action.mana_cost:
			var mana_res := Result.new()
			mana_res.target = action.source
			mana_res.kind = Result.ResultKind.MANA_CHANGED
			action.source.current_mana -= action.mana_cost
			mana_res.mana_after = action.source.current_mana
			results.append(mana_res)

		for target in action.targets:
			var prev_target_is_dead := target.is_dead

			# Perform Action
			for effect in action.effects:
				var res := effect.apply(action.source, target)
				results.append_array(res)

			if not prev_target_is_dead and target.is_dead:
				results.append(_death_result(target))

		# On Turn End
		var removed_statuses: Array[StatusEffect] = []
		for status in action.source.status_effects:
			results.append_array(status.on_turn_end(action.source))

			if status.duration > 0:
				status.duration -= 1
			if status.duration == 0:
				results.append_array(status.on_remove(action.source))
				removed_statuses.append(status)

		for status in removed_statuses:
			action.source.status_effects.erase(status)

		if action.source.is_dead:
			results.append(_death_result(action.source))

	return results


static func _death_result(target: Combatant) -> Result:
	var res := Result.new()
	res.source = null
	res.target = target
	res.kind = Result.ResultKind.DEATH
	return res
