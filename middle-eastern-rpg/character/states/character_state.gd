class_name CharacterState
extends RefCounted
## Base state. Every request is a no-op by default, so a state only
## overrides the requests it actually responds to.

var character: Character


func _init(owner_character: Character) -> void:
	character = owner_character


func enter() -> void:
	pass


func exit() -> void:
	pass


## Called every physics frame by the Character (needed for timed states like Dodge).
func physics_update(_delta: float) -> void:
	pass


func move(_direction: Vector2) -> void:
	pass


func sprint() -> void:
	pass


func sprint_release() -> void:
	pass


func dodge(_direction: Vector2) -> void:
	pass
