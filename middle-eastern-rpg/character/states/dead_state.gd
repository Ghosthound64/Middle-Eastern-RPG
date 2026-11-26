class_name DeadState
extends CharacterState
## Terminal state: every request is ignored.


func enter() -> void:
	character.halt()
	character.sprint_held = false
	character.play_pose(CharacterAnimator.Pose.DEAD)
	character.died.emit()

func stun() -> void:
	pass

func die() -> void:
	pass

func regenerates_stamina() -> bool:
	return false
