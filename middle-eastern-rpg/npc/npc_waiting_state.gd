class_name NPCWaitingState
extends NPCState
## Standing still (e.g. between schedule entries).


func enter() -> void:
	controller.stop_moving()
	controller.scan_for_enemies()  # Anyone already in view when we stop?

func on_seen(seen: Character) -> void:
	controller.start_attacking(seen)

func on_heard(position: Vector3) -> void:
	npc.face_toward(position)
