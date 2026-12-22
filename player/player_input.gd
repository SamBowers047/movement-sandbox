class_name PlayerInput
extends Node

## Device reader only. The player consumes these intents and never talks to Input.

@export var camera: Camera3D

var move_direction: Vector3 = Vector3.ZERO
var sprinting: bool = false
var jump_requested: bool = false


func _ready() -> void:
	# Children run after their parent, so read devices before Player consumes intents.
	process_physics_priority = -1


func _physics_process(_delta: float) -> void:
	_update_move_direction()
	sprinting = Input.is_action_pressed("sprint")
	if Input.is_action_just_pressed("jump"):
		jump_requested = true


func consume_jump() -> bool:
	var requested: bool = jump_requested
	jump_requested = false
	return requested


func _update_move_direction() -> void:
	var stick: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction: Vector3 = Vector3(stick.x, 0.0, stick.y)
	if camera == null:
		move_direction = local_direction.limit_length(1.0)
		return

	var camera_basis: Basis = camera.global_transform.basis
	var forward: Vector3 = -camera_basis.z
	forward.y = 0.0
	var right: Vector3 = camera_basis.x
	right.y = 0.0
	# A camera looking straight down has no usable heading on the XZ plane.
	if forward.is_zero_approx() or right.is_zero_approx():
		move_direction = local_direction.limit_length(1.0)
		return

	forward = forward.normalized()
	right = right.normalized()
	# get_vector stores forward as negative Y, so flip it onto camera forward.
	var camera_direction: Vector3 = right * stick.x + forward * -stick.y
	move_direction = camera_direction.limit_length(1.0)
