class_name IdleState
extends CharacterState
## Standing still. Any movement input switches to WalkState.


func enter() -> void:
	character.velocity.x = 0.0
	character.velocity.z = 0.0
	character.play_animation(&"Idle")


func move(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		character.change_state(WalkState.new(character))
		character.state.move(direction)  # apply this frame's input right away


func sprint() -> void:
	character.change_state(SprintState.new(character))


func dodge() -> void:
	character.change_state(DodgeState.new(character))
