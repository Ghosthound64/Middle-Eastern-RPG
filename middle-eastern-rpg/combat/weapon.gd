class_name Weapon
extends Node3D
## Base weapon. Runs the Ready -> Release -> Recovery AttackState machine.
## Subclasses create their states and decide which AttackAction to use.

signal attack_finished

@export var data: WeaponData
## Displays data.mesh. Keep it (and any hitbox) under this Weapon node so they
## follow the hand bone the weapon is attached to.
@export var mesh_instance: MeshInstance3D

var character: Character  ## Set by Character.equip_weapon().

var ready_state: AttackState
var release_state: AttackState
var recover_state: AttackState
var attack_state: AttackState  ## Currently running state; null when not attacking.

var current_action: AttackAction
var attack_held := false  ## True from attack press until attack release.


func _ready() -> void:
	_create_states()
	if mesh_instance != null and data != null:
		mesh_instance.mesh = data.mesh


func _physics_process(delta: float) -> void:
	if attack_state != null:
		attack_state.update(delta)


# --- Overridden by MeleeWeapon / RangedWeapon --------------------------------

func _create_states() -> void:
	push_error("Weapon subclasses must create ready/release/recover states.")

## Which action the next attack would use.
func select_action() -> AttackAction:
	push_error("Weapon subclasses must implement select_action().")
	return null


# --- Attack lifecycle --------------------------------------------------------

func can_attack() -> bool:
	if character == null or data == null or attack_state != null:
		return false
	var action := select_action()
	return action != null and character.stamina >= action.stamina_cost

func start_attack() -> bool:
	if not can_attack():
		return false
	current_action = select_action()
	character.use_stamina(current_action.stamina_cost)
	character.play_action(current_action)
	attack_held = true
	change_state(ready_state)
	return true

func release_attack() -> void:
	attack_held = false

## Interrupts an attack (stun, death, unequip). Does not emit attack_finished.
func cancel_attack() -> void:
	change_state(null)

func finish_attack() -> void:
	change_state(null)
	attack_finished.emit()

func change_state(new_state: AttackState) -> void:
	if attack_state != null:
		attack_state.exit()
	attack_state = new_state
	if attack_state != null:
		attack_state.enter()
