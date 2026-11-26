class_name CharacterState
extends RefCounted
## Base state. Every action defaults to "ignored"; concrete states override
## only the actions they respond to. stun() and die() transition from any state.

var character: Character


func _init(owner_character: Character) -> void:
	character = owner_character


func enter() -> void:
	pass

func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass


func move(_direction: Vector2) -> void:
	pass

func sprint() -> void:
	pass

func stop_sprint() -> void:
	pass

func dodge() -> void:
	pass

func attack() -> void:
	pass

func release_attack() -> void:
	pass

func stun() -> void:
	character.change_state(character.stunned_state)

func die() -> void:
	character.change_state(character.dead_state)


## Stamina regenerates unless a state spends it continuously.
func regenerates_stamina() -> bool:
	return true


# Shared transition helpers for the "free" states (idle / jog / sprint).

func _try_dodge() -> void:
	if character.stamina >= character.dodge_stamina_cost:
		character.change_state(character.dodge_state)

func _try_attack() -> void:
	if character.weapon != null and character.weapon.can_attack():
		character.change_state(character.attacking_state)
