class_name FirstPersonArms
extends SkeletonModifier3D
## Keeps the arms of a full-body skeleton fixed relative to the camera, however
## the camera pitches. The body stays upright (it only turns left/right with
## the mouse); the arms are swung up or down around the camera's position by
## the camera's pitch, so they always appear in the same place on screen.
##
## Runs after animations, so attack and idle animations play as authored,
## relative to the camera. Must be a child of the Skeleton3D. The node's
## built-in `influence` (0-1) blends the effect in or out.

@export var character: Character
@export var camera: Node3D
## The first bone of each arm (clavicle/shoulder, or upper arm if the rig has no
## clavicle). Everything below it (elbow, hand, fingers, the held weapon) follows.
## List each arm once; don't list a bone and one of its descendants.
@export var arm_root_bones: Array[StringName] = [&"LeftShoulder", &"RightShoulder"]
@export_range(0.0, 90.0) var max_pitch_degrees := 85.0


func _process_modification() -> void:
	var skeleton := get_skeleton()
	if skeleton == null or character == null or camera == null:
		return

	var pitch := _camera_pitch()
	if is_zero_approx(pitch):
		return

	# Everything below is expressed in the skeleton's own space.
	var to_skeleton := skeleton.global_transform.affine_inverse()
	var pivot := to_skeleton * camera.global_position
	var axis := (to_skeleton.basis * character.global_transform.basis.x).normalized()

	# Rotation of `pitch` about `axis`, passing through the camera position.
	var tilt := Basis(axis, pitch)
	var swing := Transform3D(tilt, pivot - tilt * pivot)

	for bone_name in arm_root_bones:
		var index := skeleton.find_bone(bone_name)
		if index < 0:
			continue
		skeleton.set_bone_global_pose(index, swing * skeleton.get_bone_global_pose(index))


## How far the camera looks up (+) or down (-) relative to the upright body, in radians.
func _camera_pitch() -> float:
	var limit := deg_to_rad(max_pitch_degrees)
	var forward := -(character.global_transform.basis.inverse() * camera.global_transform.basis).z
	forward = forward.normalized()
	return clampf(asin(clampf(forward.y, -1.0, 1.0)), -limit, limit)
