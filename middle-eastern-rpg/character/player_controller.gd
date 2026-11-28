class_name PlayerController
extends Node
## Turns player input into CharacterActions.
##   input_actions   -> one-shot, run when an input event fires (keyed by input string)
##   process_actions -> run every physics frame (continuous input like movement)

@export var player_character: Character
@export var camera_pivot: Node3D
@export var mouse_sensitivity: float = 0.003
@export var max_pitch_degrees: float = 85.0

var input_actions: Dictionary = {}    # String -> CharacterAction
var process_actions: Dictionary = {}  # String -> CharacterAction

var _move_action: MoveAction
var _dodge_action: DodgeAction


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	_move_action = MoveAction.new(player_character)
	process_actions["move"] = _move_action

	input_actions["sprint"] = SprintAction.new(player_character)
	input_actions["sprint_release"] = SprintReleaseAction.new(player_character)
	_dodge_action = DodgeAction.new(player_character)
	input_actions["dodge"] = _dodge_action


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative)
		return

	var input := _event_to_input_string(event)
	if input == "dodge":
		_dodge_action.direction = _get_move_direction()
	if input_actions.has(input):
		input_actions[input].execute()


func _physics_process(_delta: float) -> void:
	_move_action.direction = _get_move_direction()
	for action: CharacterAction in process_actions.values():
		action.execute()


func _get_move_direction() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")


## Yaw rotates the whole character; pitch only tilts the camera.
func _look(relative: Vector2) -> void:
	player_character.rotate_y(-relative.x * mouse_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - relative.y * mouse_sensitivity,
		deg_to_rad(-max_pitch_degrees),
		deg_to_rad(max_pitch_degrees))


## "sprint" on press, "sprint_release" on release, "dodge" on press.
func _event_to_input_string(event: InputEvent) -> String:
	if event.is_action_pressed("sprint"):
		return "sprint"
	if event.is_action_released("sprint"):
		return "sprint_release"
	if event.is_action_pressed("dodge"):
		return "dodge"
	return ""
