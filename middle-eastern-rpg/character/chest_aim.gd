class_name ChestAim
extends SkeletonModifier3D
## Tilts the upper body up and down to follow Character.aim_pitch (the camera's
## pitch for the player). Turning left/right already comes from rotating the
## whole character. Runs after animations, so it layers on top of them.
##
## Must be a child of the Skeleton3D. Use the node's built-in `influence`
## property (0-1) to blend the effect in or out.

@export var character: Character
## Spine bones from lowest to highest. The pitch is split evenly between them.
@export var spine_bones: Array[StringName] = [&"Spine", &"Spine1", &"Spine2"]
@export_range(0.0, 90.0) var max_pitch_degrees := 60.0


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if skeleton == null or character == null or spine_bones.is_empty():
		return

	var limit := deg_to_rad(max_pitch_degrees)
	var pitch := clampf(character.aim_pitch, -limit, limit) / spine_bones.size()
	if is_zero_approx(pitch):
		return

	# The character's right axis, expressed in the skeleton's space, so the
	# tilt is correct however the model is oriented under the character.
	var axis := (skeleton.global_transform.basis.inverse() * character.global_transform.basis.x).normalized()
	var tilt := Basis(axis, pitch)

	for bone_name in spine_bones:
		var index := skeleton.find_bone(bone_name)
		if index < 0:
			continue
		# Re-read each time: tilting one bone moves the ones above it.
		var pose := skeleton.get_bone_global_pose(index)
		pose.basis = tilt * pose.basis
		skeleton.set_bone_global_pose(index, pose)
