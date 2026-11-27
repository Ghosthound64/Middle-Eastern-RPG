class_name CharacterAttackState
extends CharacterState
## The character-side of an attack. It hands control to the equipped weapon's
## own AttackState machine and returns to locomotion when the weapon is done.
## Attacks never move the character: movement input is ignored (move() is not
## overridden) and the character stays planted until the attack ends.


func enter() -> void:
	character.halt()
	var weapon := character.weapon
	weapon.attack_finished.connect(_on_attack_finished, CONNECT_ONE_SHOT)
	weapon.start_attack()

func exit() -> void:
	var weapon := character.weapon
	if weapon.attack_finished.is_connected(_on_attack_finished):
		weapon.attack_finished.disconnect(_on_attack_finished)
	weapon.cancel_attack()  # No-op if the weapon already finished.

func update(_delta: float) -> void:
	character.halt()

func release_attack() -> void:
	character.weapon.release_attack()

func regenerates_stamina() -> bool:
	return false


func _on_attack_finished() -> void:
	character.return_to_locomotion()
