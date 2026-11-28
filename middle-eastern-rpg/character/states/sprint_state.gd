class_name SprintState
extends CharacterState
## Sprinting. Dodge is intentionally not overridden: you can't dodge while sprinting.


func move(direction: Vector2) -> void:
	character.set_planar_velocity(direction.limit_length(1.0), character.stats.sprint_speed)
	character.play_animation(&"Jog" if direction != Vector2.ZERO else &"Idle")


func sprint_release() -> void:
	character.change_state(DefaultState.new(character))
