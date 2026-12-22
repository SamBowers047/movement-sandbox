class_name CameraRig
extends Node3D

@export var target: Node3D
@export var mouse_sensitivity: float = 0.12
@export var stick_turn_speed: float = 120.0
@export var pitch_min_degrees: float = -60.0
@export var pitch_max_degrees: float = 30.0
@export var follow_height: float = 1.5
@export var follow_smoothing: float = 10.0
@export var arm_length: float = 4.0
@export var arm_margin: float = 0.2

var _pitch: float = 0.0

@onready var _spring_arm: SpringArm3D = %SpringArm3D


func _ready() -> void:
	_spring_arm.spring_length = arm_length
	_spring_arm.margin = arm_margin
	var arm_shape: SphereShape3D = SphereShape3D.new()
	# A sphere the size of the margin keeps the near plane from grazing walls.
	arm_shape.radius = arm_margin
	_spring_arm.shape = arm_shape
	_exclude_target_collision()
	_snap_to_target()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return

	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null and mouse_button.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion == null:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	var yaw_delta: float = deg_to_rad(-mouse_motion.relative.x * mouse_sensitivity)
	var pitch_delta: float = deg_to_rad(-mouse_motion.relative.y * mouse_sensitivity)
	_apply_look(yaw_delta, pitch_delta)


func _physics_process(delta: float) -> void:
	_follow_target(delta)
	_apply_stick_look(delta)


func _follow_target(delta: float) -> void:
	if target == null:
		return

	var follow_goal: Vector3 = target.global_position + Vector3(0.0, follow_height, 0.0)
	# The exp-based weight keeps the smoothing the same at any physics tick rate.
	var weight: float = 1.0 - exp(-follow_smoothing * delta)
	global_position = global_position.lerp(follow_goal, weight)


func _apply_stick_look(delta: float) -> void:
	var look_stick: Vector2 = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look_stick.is_zero_approx():
		return

	var turn_step: float = deg_to_rad(stick_turn_speed * delta)
	_apply_look(-look_stick.x * turn_step, -look_stick.y * turn_step)


func _apply_look(yaw_delta: float, pitch_delta: float) -> void:
	rotate_y(yaw_delta)
	_pitch = clampf(
		_pitch + pitch_delta, deg_to_rad(pitch_min_degrees), deg_to_rad(pitch_max_degrees)
	)
	_spring_arm.rotation.x = _pitch


func _exclude_target_collision() -> void:
	var collision_target: CollisionObject3D = target as CollisionObject3D
	if collision_target == null:
		return
	# The player shares the world layer, so the arm would otherwise collide with the capsule.
	_spring_arm.add_excluded_object(collision_target.get_rid())


func _snap_to_target() -> void:
	if target == null:
		return
	global_position = target.global_position + Vector3(0.0, follow_height, 0.0)
	reset_physics_interpolation()
