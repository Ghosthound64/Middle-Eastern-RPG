class_name AttackAction
extends Resource
## One step of a melee combo, or a bow shot. The animation drives timing.
## Add two markers to the Animation (Animation editor: right-click the
## timeline -> Add Marker; needs Godot 4.3+):
##   "release"  - when the hitbox goes live (melee) / the bow reaches full draw
##   "recovery" - when the hitbox turns off (melee) / the arrow has been loosed
## These split the animation into the Ready, Release and Recovery phases.

const RELEASE_MARKER := &"release"
const RECOVERY_MARKER := &"recovery"
const DEFAULT_RELEASE_FRACTION := 0.3   ## Used if the marker is missing.
const DEFAULT_RECOVERY_FRACTION := 0.6  ## Used if the marker is missing.

@export var action_name := "attack"
@export var animation: Animation  ## Animates the character's skeleton.
@export var speed_scale := 1.0
@export var fallback_duration := 0.8  ## Only used when no animation is set.
@export var stamina_cost := 10.0
@export var blunt_damage := 0
@export var cut_damage := 0
@export_range(0.0, 1.0) var crit_chance := 0.1


## Seconds from the start until the Release phase. (Bow: the draw time.)
func get_ready_time() -> float:
	return _release_start() / _speed()

## Seconds the Release phase lasts. (Melee: how long the hitbox is live.)
func get_release_time() -> float:
	return (_recovery_start() - _release_start()) / _speed()

## Seconds from the end of Release until the action is over.
func get_recovery_time() -> float:
	return (_length() - _recovery_start()) / _speed()


func build_hit(source: Character) -> Hit:
	var hit := Hit.new()
	hit.source = source
	hit.blunt = blunt_damage
	hit.cut = cut_damage
	hit.crit_chance = crit_chance
	return hit


func _speed() -> float:
	return maxf(speed_scale, 0.01)

func _length() -> float:
	return animation.length if animation != null else fallback_duration

func _release_start() -> float:
	return _marker_time(RELEASE_MARKER, DEFAULT_RELEASE_FRACTION)

func _recovery_start() -> float:
	return maxf(_marker_time(RECOVERY_MARKER, DEFAULT_RECOVERY_FRACTION), _release_start())

func _marker_time(marker: StringName, default_fraction: float) -> float:
	if animation != null and animation.has_marker(marker):
		return animation.get_marker_time(marker)
	return _length() * default_fraction
