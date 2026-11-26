class_name CharacterAnimator
extends Node
## Plays animations on the character's skeleton through its AnimationPlayer.
##
## Two sources of animation:
##  - "Pose" animations (idle, jog, ...) live in the character's own
##    AnimationPlayer libraries; assign their names below.
##  - Attack animations belong to weapons (AttackAction.animation). They are
##    registered at runtime in a "weapon" library on this AnimationPlayer, so a
##    weapon's animations work on any character that shares the skeleton rig.

enum Pose { IDLE, JOG, SPRINT, DODGE, STUNNED, DEAD }

const WEAPON_LIBRARY := &"weapon"

@export var animation_player: AnimationPlayer
@export var blend_time := 0.1
## Path (relative to the AnimationPlayer's root node) to the root bone's
## position track, e.g. "Skeleton3D:Hips". Attack movement comes from this track.
@export var root_motion_track: NodePath

@export_group("Pose animations")
## Names as they appear in the AnimationPlayer (e.g. "idle" or "locomotion/idle").
@export var idle_animation := &"idle"
@export var jog_animation := &"jog"
@export var sprint_animation := &"sprint"
@export var dodge_animation := &"dodge"
@export var stunned_animation := &"stunned"
@export var dead_animation := &"dead"  ## Should not loop; it holds on its last frame.

var _weapon_library := AnimationLibrary.new()


func _ready() -> void:
	animation_player.add_animation_library(WEAPON_LIBRARY, _weapon_library)
	animation_player.root_motion_track = root_motion_track
	# Animate in the physics step so root motion lines up with the character's movement.
	animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS


func play_pose(pose: Pose) -> void:
	_play(_pose_animation(pose))

func play_action(action: AttackAction) -> void:
	if action.animation == null:
		return
	var key := _register(action.animation)
	_play(StringName("%s/%s" % [WEAPON_LIBRARY, key]), action.speed_scale)

## How far the root bone moved during the last animation step, in the
## character's local space (the root bone itself is not displaced visually).
func get_root_motion_position() -> Vector3:
	return animation_player.get_root_motion_position()

## Freezes the current animation in place (e.g. a bow held at full draw).
func hold() -> void:
	animation_player.pause()

## Continues an animation frozen by hold() from where it stopped.
func resume() -> void:
	animation_player.play()


func _pose_animation(pose: Pose) -> StringName:
	match pose:
		Pose.IDLE: return idle_animation
		Pose.JOG: return jog_animation
		Pose.SPRINT: return sprint_animation
		Pose.DODGE: return dodge_animation
		Pose.STUNNED: return stunned_animation
		_: return dead_animation

func _register(animation: Animation) -> StringName:
	var key := StringName(str(animation.get_instance_id()))
	if not _weapon_library.has_animation(key):
		_weapon_library.add_animation(key, animation)
	return key

func _play(animation_name: StringName, speed := 1.0) -> void:
	if not animation_player.has_animation(animation_name):
		push_warning("CharacterAnimator: missing animation '%s'" % animation_name)
		return
	animation_player.play(animation_name, blend_time, speed)
