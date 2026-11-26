class_name NPCState
extends RefCounted
## Base NPC state. NPC states are driven by detections (onSeen / onHeard)
## rather than by input, and they steer the controlled Character.

var controller: NPC
var npc: Character:
	get:
		return controller.character


func _init(owner_controller: NPC) -> void:
	controller = owner_controller


func enter() -> void:
	pass

func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass

## Called only for living enemies the NPC has line of sight to.
func on_seen(_seen: Character) -> void:
	pass

func on_heard(_position: Vector3) -> void:
	pass
