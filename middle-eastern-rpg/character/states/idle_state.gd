class_name IdleState
extends CharacterState


func enter() -> void:
	character.halt()
	character.play_pose(CharacterAnimator.Pose.IDLE)

func move(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		character.change_state(character.jog_state)

func dodge() -> void:
	_try_dodge()

func attack() -> void:
	_try_attack()
