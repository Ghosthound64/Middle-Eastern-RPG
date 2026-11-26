class_name RangedWeaponData
extends WeaponData

@export var shot: AttackAction  ## ready_time is the bow's draw time.
@export var projectile_scene: PackedScene  ## Root node must use arrow.gd.
@export var arrow_speed := 40.0
