class_name InputHandler
extends Node
## Turns player input into CharacterCommands for player_character.
##
## Required Input Map actions: move_left, move_right, move_forward, move_back,
## sprint, dodge, attack.
##
## Esc releases the mouse; clicking the game window captures it again.

const MAX_LOOK_PITCH := deg_to_rad(85.0)

@export var player_character: Character
@export var camera_pivot: Node3D  ## Optional: pitched by mouse look.
@export var mouse_sensitivity := 0.003

## Action name -> CharacterCommand for press/release actions.
## (Typed as Dictionary[String, CharacterCommand] on Godot 4.4+.)
var input_commands: Dictionary = {}

var _move_command: MoveCommand
var _pitch := 0.0


func _ready() -> void:
	_move_command = MoveCommand.new(player_character)
	input_commands = {
		"sprint": SprintCommand.new(player_character),
		"dodge": DodgeCommand.new(player_character),
		"attack": AttackCommand.new(player_character),
	}
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Mouse look lives in _input (not _unhandled_input) so UI controls can't
## swallow mouse motion and make the camera stop responding.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_look(event.relative)
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		# The window lost the mouse (alt-tab, Esc...). Take it back, and don't
		# let this click count as an attack.
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		return
	for action in input_commands:
		if event.is_action_pressed(action):
			input_commands[action].execute()
		elif event.is_action_released(action):
			input_commands[action].release()


func _physics_process(_delta: float) -> void:
	_move_command.direction = Input.get_vector(
		"move_left", "move_right", "move_forward", "move_back")
	_move_command.execute()


func _look(relative: Vector2) -> void:
	player_character.rotate_y(-relative.x * mouse_sensitivity)
	_pitch = clampf(_pitch - relative.y * mouse_sensitivity, -MAX_LOOK_PITCH, MAX_LOOK_PITCH)
	if camera_pivot != null:
		camera_pivot.rotation.x = _pitch
