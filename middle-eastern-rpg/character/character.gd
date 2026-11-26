class_name Character
extends CharacterBody3D
## Actor shared by the player and NPCs. Owns the stats and a CharacterState
## state machine. Callers (InputHandler, NPC) request actions; the current
## state decides what each request actually does.

signal died

@export var character_name := ""
@export var weapon: Weapon

@export_group("Rig")
@export var animator: CharacterAnimator  ## Optional; without it nothing animates.
## BoneAttachment3D on the hand bone. Equipped weapons are parented to it.
@export var weapon_socket: Node3D
## Camera (player) or head (NPC). Projectiles are fired from its transform.
@export var aim_origin: Node3D

@export_group("Stats")
@export var max_health := 100
@export var max_stamina := 100.0
@export var max_mana := 100
@export var blunt_armor := 0  ## Flat reduction to blunt damage taken.
@export var crit_armor := 0   ## Each point lowers incoming crit chance by 1%.

@export_group("Movement")
@export var jog_speed := 4.0
@export var sprint_speed := 7.0
@export var dodge_speed := 10.0
@export var dodge_duration := 0.35
@export var stun_duration := 1.0

@export_group("Stamina")
@export var dodge_stamina_cost := 20.0
@export var sprint_stamina_per_second := 15.0
@export var stamina_regen_per_second := 12.0

var health: int
var stamina: float
var mana: int

var state: CharacterState
## Local-space movement input: x = strafe right, y = back (negative y is forward).
var move_direction := Vector2.ZERO
var sprint_held := false

var idle_state: IdleState
var jog_state: JogState
var sprint_state: SprintState
var dodge_state: DodgeState
var attacking_state: CharacterAttackState
var stunned_state: StunnedState
var dead_state: DeadState

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	health = max_health
	stamina = max_stamina
	mana = max_mana

	idle_state = IdleState.new(self)
	jog_state = JogState.new(self)
	sprint_state = SprintState.new(self)
	dodge_state = DodgeState.new(self)
	attacking_state = CharacterAttackState.new(self)
	stunned_state = StunnedState.new(self)
	dead_state = DeadState.new(self)

	if weapon != null:
		equip_weapon(weapon)
	change_state(idle_state)


func _physics_process(delta: float) -> void:
	state.update(delta)
	if state.regenerates_stamina():
		stamina = minf(stamina + stamina_regen_per_second * delta, max_stamina)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()


# --- Action requests (forwarded to the current state) ------------------------

func move(direction: Vector2) -> void:
	move_direction = direction
	state.move(direction)

func sprint() -> void:
	sprint_held = true
	state.sprint()

func stop_sprint() -> void:
	sprint_held = false
	state.stop_sprint()

func dodge() -> void:
	state.dodge()

func attack() -> void:
	state.attack()

func release_attack() -> void:
	state.release_attack()

func stun() -> void:
	state.stun()

func die() -> void:
	state.die()


# --- State machine -----------------------------------------------------------

func change_state(new_state: CharacterState) -> void:
	if state != null:
		state.exit()
	state = new_state
	state.enter()

func return_to_locomotion() -> void:
	change_state(jog_state if move_direction != Vector2.ZERO else idle_state)


# --- Helpers used by states --------------------------------------------------

func equip_weapon(new_weapon: Weapon) -> void:
	if weapon != null and weapon != new_weapon:
		weapon.cancel_attack()
	weapon = new_weapon
	weapon.character = self
	if weapon_socket != null and weapon.get_parent() != weapon_socket:
		weapon.reparent(weapon_socket, false)

func play_pose(pose: CharacterAnimator.Pose) -> void:
	if animator != null:
		animator.play_pose(pose)

func play_action(action: AttackAction) -> void:
	if animator != null:
		animator.play_action(action)

func hold_animation() -> void:
	if animator != null:
		animator.hold()

func resume_animation() -> void:
	if animator != null:
		animator.resume()

func use_stamina(amount: float) -> void:
	stamina = maxf(stamina - amount, 0.0)

func local_to_world(direction: Vector2) -> Vector3:
	return global_transform.basis * Vector3(direction.x, 0.0, direction.y)

func move_with_speed(speed: float) -> void:
	var world_direction := local_to_world(move_direction)
	velocity.x = world_direction.x * speed
	velocity.z = world_direction.z * speed

## Moves the character by the animation's root motion for this physics step,
## in the direction the character is facing. Ignores all movement input.
func apply_root_motion(delta: float) -> void:
	if animator == null or delta <= 0.0:
		halt()
		return
	var facing := global_transform.basis.get_rotation_quaternion()
	var motion := facing * animator.get_root_motion_position()
	velocity.x = motion.x / delta
	velocity.z = motion.z / delta

func halt() -> void:
	velocity.x = 0.0
	velocity.z = 0.0

## Turns to look at a position (used by NPCs). Locked while attacking, so an
## attack always plays out in the direction the character was facing.
func face_toward(target_position: Vector3) -> void:
	if state is CharacterAttackState:
		return
	var flat_target := Vector3(target_position.x, global_position.y, target_position.z)
	if flat_target.distance_squared_to(global_position) > 0.001:
		look_at(flat_target, Vector3.UP)

## Alerts every NPC controller; each one decides whether it is close enough to hear.
func make_noise() -> void:
	get_tree().call_group("npc_controllers", "on_heard", global_position)


# --- Damage ------------------------------------------------------------------

func take_hit(hit: Hit) -> void:
	if state is DeadState:
		return

	var damage := maxi(hit.blunt - blunt_armor, 0)
	var crit_chance := clampf(hit.crit_chance - crit_armor / 100.0, 0.0, 1.0)
	if randf() < crit_chance:
		damage += hit.cut  # Critical hits are what apply cut damage.

	health = maxi(health - damage, 0)
	make_noise()
	if health == 0:
		die()
