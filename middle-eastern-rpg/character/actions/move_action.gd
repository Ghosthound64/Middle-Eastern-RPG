class_name MoveAction
extends CharacterAction

var direction: Vector2 = Vector2.ZERO


func execute() -> void:
	character.move(direction)
