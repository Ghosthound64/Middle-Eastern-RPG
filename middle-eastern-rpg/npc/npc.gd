class_name NPC
extends Node
## Controller that drives a Character with an NPCState state machine, the
## same way InputHandler drives the player's Character.
##
## Add as a child of (or next to) the Character, then assign `character`.
## Optional: an Area3D for sight and a NavigationAgent3D for pathfinding.

@export var character: Character
## Names or groups this NPC is hostile to, e.g. ["player", "bandits"].
@export var enemies: Array[String] = []
@export var vision_area: Area3D
@export var nav_agent: NavigationAgent3D
@export var hearing_range := 20.0
@export var attack_range := 2.0  ## Use a larger value for archers.

const EYE_HEIGHT := 1.6

var state: NPCState
var waiting_state: NPCWaitingState
var traveling_state: NPCTravelingState
var attacking_state: NPCAttackingState
var dead_state: NPCDeadState


func _ready() -> void:
	set_physics_process(false)  # Until the Character has finished _ready().
	add_to_group("npc_controllers")

	waiting_state = NPCWaitingState.new(self)
	traveling_state = NPCTravelingState.new(self)
	attacking_state = NPCAttackingState.new(self)
	dead_state = NPCDeadState.new(self)

	character.died.connect(_on_character_died)
	if vision_area != null:
		vision_area.body_entered.connect(_on_vision_body_entered)

	if not character.is_node_ready():
		await character.ready
	change_state(waiting_state)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	state.update(delta)


# --- Detection ---------------------------------------------------------------

func on_seen(seen: Character) -> void:
	if state == null or seen == character or seen.state is DeadState or not is_enemy(seen):
		return
	state.on_seen(seen)

func on_heard(position: Vector3) -> void:
	if state == null:
		return
	var distance := character.global_position.distance_to(position)
	# Ignore our own noises (distance ~0) and anything out of earshot.
	if distance < 0.5 or distance > hearing_range:
		return
	state.on_heard(position)

func is_enemy(other: Character) -> bool:
	for tag in enemies:
		if other.character_name == tag or other.is_in_group(tag):
			return true
	return false

func scan_for_enemies() -> void:
	if vision_area == null:
		return
	for body in vision_area.get_overlapping_bodies():
		_on_vision_body_entered(body)


# --- State machine -----------------------------------------------------------

func change_state(new_state: NPCState) -> void:
	if state != null:
		state.exit()
	state = new_state
	state.enter()

func start_attacking(target: Character) -> void:
	attacking_state.target = target
	change_state(attacking_state)

## Entry point for a schedule system: walk to a position, then wait.
func travel_to(destination: Vector3) -> void:
	traveling_state.destination = destination
	change_state(traveling_state)


# --- Movement helpers used by states -----------------------------------------

func move_toward_position(target_position: Vector3) -> void:
	var next_position := target_position
	if nav_agent != null:
		nav_agent.target_position = target_position
		next_position = nav_agent.get_next_path_position()
	character.face_toward(next_position)
	character.move(Vector2(0.0, -1.0))  # Forward, relative to facing.

func stop_moving() -> void:
	character.move(Vector2.ZERO)


# --- Internals ---------------------------------------------------------------

func _on_vision_body_entered(body: Node3D) -> void:
	if body is Character and _has_line_of_sight(body):
		on_seen(body)

func _has_line_of_sight(target: Node3D) -> bool:
	var from := character.global_position + Vector3.UP * EYE_HEIGHT
	var to := target.global_position + Vector3.UP * EYE_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [character.get_rid()]
	var result := character.get_world_3d().direct_space_state.intersect_ray(query)
	return result.is_empty() or result.collider == target

func _on_character_died() -> void:
	change_state(dead_state)
