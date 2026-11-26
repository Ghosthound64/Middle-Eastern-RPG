class_name Arrow
extends Area3D
## Projectile fired by RangedWeapon. Needs a CollisionShape3D child.

@export var gravity := 9.8
@export var lifetime := 10.0

var velocity := Vector3.ZERO

var _hit: Hit
var _shooter: Character


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)


func launch(origin: Transform3D, speed: float, hit: Hit, shooter: Character) -> void:
	global_transform = origin
	velocity = -origin.basis.z * speed
	_hit = hit
	_shooter = shooter


func _physics_process(delta: float) -> void:
	velocity.y -= gravity * delta
	global_position += velocity * delta
	if velocity.length_squared() > 0.01:
		look_at(global_position + velocity)


func _on_body_entered(body: Node3D) -> void:
	if body == _shooter:
		return
	if body.has_method("take_hit"):
		body.take_hit(_hit)
	queue_free()
