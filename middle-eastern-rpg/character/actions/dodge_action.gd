class_name DodgeAction
extends CharacterAction

var direction: Vector2 = Vector2.ZERO


func execute() -> void:
	character.dodge(direction)
