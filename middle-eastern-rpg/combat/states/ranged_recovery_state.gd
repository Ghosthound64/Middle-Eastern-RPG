class_name RangedRecoveryState
extends AttackState


func update(delta: float) -> void:
	super.update(delta)
	if elapsed >= weapon.current_action.get_recovery_time():
		weapon.finish_attack()
