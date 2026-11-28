class_name WalkState
extends CharacterState
## Moving at default_speed. No movement input switches back to IdleState.


func enter() -> void:
	character.play_animation(&"Walk")


func move(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		character.change_state(IdleState.new(character))
		return
	character.set_planar_velocity(direction.limit_length(1.0), character.stats.default_speed)


func sprint() -> void:
	character.change_state(SprintState.new(character))


func dodge() -> void:
	character.change_state(DodgeState.new(character))
