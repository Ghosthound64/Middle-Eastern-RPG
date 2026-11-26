class_name RangedWeapon
extends Weapon
## Bow-style weapon: draws while attack is held, fires when it is released.

## Fallback spawn point (its -Z axis is the firing direction), used only when
## the character has no aim_origin.
@export var muzzle: Marker3D


func _create_states() -> void:
	ready_state = RangedReadyState.new(self)
	release_state = RangedReleaseState.new(self)
	recover_state = RangedRecoveryState.new(self)

func select_action() -> AttackAction:
	return (data as RangedWeaponData).shot


func fire() -> void:
	var ranged_data := data as RangedWeaponData
	var arrow := ranged_data.projectile_scene.instantiate() as Arrow
	get_tree().current_scene.add_child(arrow)
	var origin := global_transform
	if character.aim_origin != null:
		origin = character.aim_origin.global_transform  # Fire where the character looks.
	elif muzzle != null:
		origin = muzzle.global_transform
	arrow.launch(origin, ranged_data.arrow_speed, current_action.build_hit(character), character)
