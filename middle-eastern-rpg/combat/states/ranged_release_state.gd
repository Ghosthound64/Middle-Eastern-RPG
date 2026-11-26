class_name RangedReleaseState
extends AttackState
## Looses the arrow on entry, then holds briefly for the release animation.


func enter() -> void:
	super.enter()
	(weapon as RangedWeapon).fire()

func update(delta: float) -> void:
	super.update(delta)
	if elapsed >= weapon.current_action.get_release_time():
		weapon.change_state(weapon.recover_state)
