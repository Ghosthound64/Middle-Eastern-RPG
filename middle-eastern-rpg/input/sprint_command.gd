class_name SprintCommand
extends CharacterCommand


func execute() -> void:
	character.sprint()

func release() -> void:
	character.stop_sprint()
