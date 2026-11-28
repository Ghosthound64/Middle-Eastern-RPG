class_name DefaultState
extends CharacterState
## Standing and walking. Plays idle or walk depending on movement input.


func move(direction: Vector2) -> void:
	character.set_planar_velocity(direction.limit_length(1.0), character.stats.default_speed)
	character.play_animation(&"Walk" if direction != Vector2.ZERO else &"Idle")


func sprint() -> void:
	character.change_state(SprintState.new(character))


func dodge(direction: Vector2) -> void:
	character.change_state(DodgeState.new(character, direction))
