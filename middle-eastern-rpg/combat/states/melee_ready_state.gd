class_name MeleeReadyState
extends AttackState
## Wind-up before the blow lands.


func update(delta: float) -> void:
	super.update(delta)
	if elapsed >= weapon.current_action.get_ready_time():
		weapon.change_state(weapon.release_state)
