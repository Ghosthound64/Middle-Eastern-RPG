class_name DodgeState
extends CharacterState
## Moves in a fixed world direction for dodge_duration, ignoring all other
## requests, then returns to DefaultState. Movement is code-driven (no root motion).

var _input_direction: Vector2
var _direction: Vector3 = Vector3.ZERO
var _time_left: float = 0.0


## direction is local-space input (x = right, y = back); zero dodges backward.
func _init(owner_character: Character, direction: Vector2) -> void:
	super(owner_character)
	_input_direction = direction


func enter() -> void:
	var input := _input_direction
	if input == Vector2.ZERO:
		input = Vector2(0.0, 1.0)
	_direction = (character.global_transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	_time_left = character.stats.dodge_duration
	character.play_animation(&"Dodge")


func physics_update(delta: float) -> void:
	character.velocity.x = _direction.x * character.stats.dodge_speed
	character.velocity.z = _direction.z * character.stats.dodge_speed
	_time_left -= delta
	if _time_left <= 0.0:
		character.change_state(DefaultState.new(character))
