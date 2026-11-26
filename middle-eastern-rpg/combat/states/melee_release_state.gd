class_name MeleeReleaseState
extends AttackState
## The hitbox is live. Each body is hit at most once per attack.

var _hit: Hit
var _already_hit: Array[Node3D] = []


func enter() -> void:
	super.enter()
	_already_hit.clear()
	_hit = weapon.current_action.build_hit(character)
	(weapon as MeleeWeapon).set_hitbox_active(true)

func exit() -> void:
	(weapon as MeleeWeapon).set_hitbox_active(false)

func update(delta: float) -> void:
	super.update(delta)
	_hit_bodies_in_range()
	if elapsed >= weapon.current_action.get_release_time():
		weapon.change_state(weapon.recover_state)


func _hit_bodies_in_range() -> void:
	for body in (weapon as MeleeWeapon).get_bodies_in_hitbox():
		if body == character or body in _already_hit:
			continue
		_already_hit.append(body)
		if body.has_method("take_hit"):
			body.take_hit(_hit)
