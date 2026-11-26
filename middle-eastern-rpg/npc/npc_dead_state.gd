class_name NPCDeadState
extends NPCState
## Terminal state: the controller stops thinking. The Character's own
## DeadState handles the body.


func enter() -> void:
	controller.stop_moving()
	controller.set_physics_process(false)
