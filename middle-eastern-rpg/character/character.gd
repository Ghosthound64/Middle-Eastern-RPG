class_name Character
extends CharacterBody3D
## Context for the state pattern. Players and NPCs can both use this;
## the Character only forwards calls to its current state.

@export var stats: CharacterStats
@export var anim_player: AnimationPlayer

var state: CharacterState

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	# Run after the PlayerController (its child) so input is never a frame stale.
	process_physics_priority = 1
	if stats == null:
		stats = CharacterStats.new()
	change_state(DefaultState.new(self))


func _physics_process(delta: float) -> void:
	state.physics_update(delta)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()


# --- State machine ---------------------------------------------------------

func change_state(new_state: CharacterState) -> void:
	if state != null:
		state.exit()
	state = new_state
	state.enter()


# --- Requests, forwarded to the current state --------------------------------

func move(direction: Vector2) -> void:
	state.move(direction)


func sprint() -> void:
	state.sprint()


func sprint_release() -> void:
	state.sprint_release()


func dodge(direction: Vector2) -> void:
	state.dodge(direction)


# --- Helpers for states ------------------------------------------------------

## Sets horizontal velocity from a local-space input direction (x = right, y = back).
func set_planar_velocity(direction: Vector2, speed: float) -> void:
	var world_dir := global_transform.basis * Vector3(direction.x, 0.0, direction.y)
	velocity.x = world_dir.x * speed
	velocity.z = world_dir.z * speed


func play_animation(anim_name: StringName) -> void:
	if anim_player != null and anim_player.has_animation(anim_name):
		if anim_player.current_animation != anim_name:
			anim_player.play(anim_name)
