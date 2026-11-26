class_name NPCAttackingState
extends NPCState
## Chases the target, then attacks once in range. Holds the attack for the
## action's ready time before releasing, so melee swings and bow draws both work.
## Once an attack has started the NPC neither steers nor turns: the animation's
## root motion carries it, in the direction it was facing.

const RELEASE_MARGIN := 0.05

var target: Character

var _hold_time := 0.0


func enter() -> void:
	_hold_time = 0.0

func exit() -> void:
	controller.stop_moving()
	npc.release_attack()

func update(delta: float) -> void:
	if not is_instance_valid(target) or target.state is DeadState:
		controller.change_state(controller.waiting_state)
		return

	if npc.state is CharacterAttackState:
		_continue_attack(delta)
		return

	var flat_offset := target.global_position - npc.global_position
	flat_offset.y = 0.0
	if flat_offset.length() > controller.attack_range:
		controller.move_toward_position(target.global_position)
		return

	controller.stop_moving()
	npc.face_toward(target.global_position)
	_hold_time = 0.0
	npc.attack()  # Ignored if the weapon is busy or stamina is too low.


func _continue_attack(delta: float) -> void:
	if not npc.weapon.attack_held:
		return
	_hold_time += delta
	if _hold_time >= npc.weapon.current_action.get_ready_time() + RELEASE_MARGIN:
		npc.release_attack()
