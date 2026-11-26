class_name MeleeWeaponData
extends WeaponData

## Actions played in order, one per attack, looping after the last. Each
## action carries its own character animation, damage and stamina cost.
@export var combo: Array[AttackAction] = []
