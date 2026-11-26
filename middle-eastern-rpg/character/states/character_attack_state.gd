class_name CharacterAttackState
extends CharacterState
## The character-side of an attack. It hands control to the equipped weapon's
## own AttackState machine and returns to locomotion when the weapon is done.
## Movement input is ignored (move() is not overridden); the only movement is
## the attack animation's root motion.


func enter() -> void:
	character.halt()  # From here on, only the animation's root motion moves us.
	var weapon := character.weapon
	weapon.attack_finished.connect(_on_attack_finished, CONNECT_ONE_SHOT)
	weapon.start_attack()

func exit() -> void:
	var weapon := character.weapon
	if weapon.attack_finished.is_connected(_on_attack_finished):
		weapon.attack_finished.disconnect(_on_attack_finished)
	weapon.cancel_attack()  # No-op if the weapon already finished.

func update(delta: float) -> void:
	character.apply_root_motion(delta)

func release_attack() -> void:
	character.weapon.release_attack()

func regenerates_stamina() -> bool:
	return false


func _on_attack_finished() -> void:
	character.return_to_locomotion()
