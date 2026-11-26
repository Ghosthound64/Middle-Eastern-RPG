class_name InputHandler
extends Node
## Turns player input into CharacterCommands for player_character.
##
## Required Input Map actions: move_left, move_right, move_forward, move_back,
## sprint, dodge, attack.

@export var player_character: Character
@export var camera_pivot: Node3D  ## Optional: pitched by mouse look.
@export var mouse_sensitivity := 0.003

## Action name -> CharacterCommand for press/release actions.
## (Typed as Dictionary[String, CharacterCommand] on Godot 4.4+.)
var input_commands: Dictionary = {}

var _move_command: MoveCommand


func _ready() -> void:
	_move_command = MoveCommand.new(player_character)
	input_commands = {
		"sprint": SprintCommand.new(player_character),
		"dodge": DodgeCommand.new(player_character),
		"attack": AttackCommand.new(player_character),
	}
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative)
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
	if camera_pivot != null:
		camera_pivot.rotate_x(-relative.y * mouse_sensitivity)
		camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -1.4, 1.4)
