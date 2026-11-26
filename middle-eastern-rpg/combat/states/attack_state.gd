class_name AttackState
extends RefCounted
## Base for the Ready / Release / Recovery states. Tracks time spent in the
## state; subclasses decide when to move on via weapon.change_state().

var weapon: Weapon
var character: Character:
	get:
		return weapon.character

var elapsed := 0.0


func _init(owner_weapon: Weapon) -> void:
	weapon = owner_weapon


func enter() -> void:
	elapsed = 0.0

func exit() -> void:
	pass

func update(delta: float) -> void:
	elapsed += delta
