class_name StunnedState
extends CharacterState

var _elapsed := 0.0


func enter() -> void:
	_elapsed = 0.0
	character.halt()
	character.play_pose(CharacterAnimator.Pose.STUNNED)

func update(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= character.stun_duration:
		character.return_to_locomotion()

func stun() -> void:
	pass  # Already stunned.
