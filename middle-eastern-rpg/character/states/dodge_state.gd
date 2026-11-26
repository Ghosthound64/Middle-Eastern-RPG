class_name DodgeState
extends CharacterState
## A short burst in the held direction (backward if no direction is held).
## Locked in until it finishes; only stun() and die() can interrupt it.

var _elapsed := 0.0
var _dodge_velocity := Vector3.ZERO


func enter() -> void:
	_elapsed = 0.0
	character.use_stamina(character.dodge_stamina_cost)
	var local_direction := character.move_direction
	if local_direction == Vector2.ZERO:
		local_direction = Vector2(0.0, 1.0)
	_dodge_velocity = character.local_to_world(local_direction) * character.dodge_speed
	character.make_noise()
	character.play_pose(CharacterAnimator.Pose.DODGE)

func update(delta: float) -> void:
	_elapsed += delta
	character.velocity.x = _dodge_velocity.x
	character.velocity.z = _dodge_velocity.z
	if _elapsed >= character.dodge_duration:
		character.return_to_locomotion()

func regenerates_stamina() -> bool:
	return false
