class_name MeleeWeapon
extends Weapon
## Each attack plays the next action in data.combo, looping back to the first
## after the last. Change how the index advances or resets (e.g. reset after a
## pause) in start_attack().

## Area3D covering the blade's reach. It only reports hits during Release.
@export var hitbox: Area3D

var _combo_index := 0


func _ready() -> void:
	super._ready()
	set_hitbox_active(false)


func _create_states() -> void:
	ready_state = MeleeReadyState.new(self)
	release_state = MeleeReleaseState.new(self)
	recover_state = MeleeRecoveryState.new(self)

## The action the next attack will use (null if the combo is empty).
func select_action() -> AttackAction:
	var combo := (data as MeleeWeaponData).combo
	if combo.is_empty():
		return null
	return combo[_combo_index % combo.size()]

func start_attack() -> bool:
	var started := super.start_attack()
	if started:
		_combo_index = (_combo_index + 1) % (data as MeleeWeaponData).combo.size()
	return started


func set_hitbox_active(active: bool) -> void:
	if hitbox != null:
		hitbox.monitoring = active

func get_bodies_in_hitbox() -> Array[Node3D]:
	if hitbox == null:
		return []
	return hitbox.get_overlapping_bodies()
