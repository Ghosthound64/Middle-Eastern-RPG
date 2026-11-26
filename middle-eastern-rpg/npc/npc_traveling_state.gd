class_name NPCTravelingState
extends NPCState
## Walking to a destination, usually set by the NPC's schedule.

const ARRIVE_DISTANCE := 1.0

var destination := Vector3.ZERO


func update(_delta: float) -> void:
	var flat_offset := npc.global_position - destination
	flat_offset.y = 0.0
	if flat_offset.length() <= ARRIVE_DISTANCE:
		controller.change_state(controller.waiting_state)
		return
	controller.move_toward_position(destination)

func on_seen(seen: Character) -> void:
	controller.start_attacking(seen)
