class_name MoveCommand
extends CharacterCommand
## Polled every physics frame by InputHandler, which sets direction first.

var direction := Vector2.ZERO


func execute() -> void:
	character.move(direction)
