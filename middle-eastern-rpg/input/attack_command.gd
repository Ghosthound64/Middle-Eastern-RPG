class_name AttackCommand
extends CharacterCommand
## Press starts the attack; release lets go of it (fires a drawn bow).


func execute() -> void:
	character.attack()

func release() -> void:
	character.release_attack()
