class_name JogState
extends CharacterState
## Default movement. Resumes sprinting if the sprint button is still held.


func enter() -> void:
	character.play_pose(CharacterAnimator.Pose.JOG)

func update(_delta: float) -> void:
	if character.sprint_held and _try_sprint():
		return
	character.move_with_speed(character.jog_speed)

func move(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		character.change_state(character.idle_state)

func sprint() -> void:
	_try_sprint()

func dodge() -> void:
	_try_dodge()

func attack() -> void:
	_try_attack()


func _try_sprint() -> bool:
	if character.move_direction == Vector2.ZERO or character.stamina <= 0.0:
		return false
	character.change_state(character.sprint_state)
	return true
