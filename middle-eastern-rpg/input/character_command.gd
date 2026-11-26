class_name CharacterCommand
extends RefCounted
## One input action bound to a Character. execute() runs on press;
## release() runs on release (only needed by held actions like sprint/attack).

var character: Character


func _init(target_character: Character) -> void:
	character = target_character


func execute() -> void:
	pass

func release() -> void:
	pass
