class_name SprintState
extends CharacterState
## Costs stamina every second. dodge() is intentionally not overridden:
## the player can't dodge while sprinting.

const NOISE_INTERVAL := 0.5

var _noise_timer := 0.0


func enter() -> void:
	_noise_timer = 0.0
	character.play_pose(CharacterAnimator.Pose.SPRINT)

func update(delta: float) -> void:
	if character.stamina <= 0.0:
		character.sprint_held = false  # Exhausted: the button must be pressed again.
		character.return_to_locomotion()
		return

	character.stamina = maxf(
		character.stamina - character.sprint_stamina_per_second * delta, 0.0)
	character.move_with_speed(character.sprint_speed)

	_noise_timer -= delta
	if _noise_timer <= 0.0:
		character.make_noise()
		_noise_timer = NOISE_INTERVAL

func move(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		character.change_state(character.idle_state)

func stop_sprint() -> void:
	character.return_to_locomotion()

func attack() -> void:
	_try_attack()

func regenerates_stamina() -> bool:
	return false
