class_name CharacterAction
extends RefCounted
## Command pattern: one action = one request made on a Character.

var character: Character


func _init(target: Character) -> void:
	character = target


func execute() -> void:
	pass
