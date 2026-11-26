class_name RangedReadyState
extends AttackState
## Drawing the bow. At full draw the animation freezes until attack is
## released, then it resumes (the shot). Letting go before a full draw
## cancels the shot.

var _holding := false


func enter() -> void:
	super.enter()
	_holding = false

func update(delta: float) -> void:
	super.update(delta)
	var fully_drawn := elapsed >= weapon.current_action.get_ready_time()

	if weapon.attack_held:
		if fully_drawn and not _holding:
			_holding = true
			character.hold_animation()
		return

	if fully_drawn:
		if _holding:
			character.resume_animation()
		weapon.change_state(weapon.release_state)
	else:
		weapon.finish_attack()
