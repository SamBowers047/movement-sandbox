class_name Player
extends CharacterBody3D

signal landed(fall_speed: float)

@export var settings: PlayerSettings

var _gravity: float = 0.0
var _step_collision: KinematicCollision3D
# Spawn is treated as grounded so the first settle does not count as a landing.
var _was_on_floor: bool = true

@onready var _player_input: PlayerInput = %PlayerInput
@onready var _visuals: Node3D = %Visuals


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	_step_collision = KinematicCollision3D.new()
	# Snap must cover the same rise the step-up is allowed to climb.
	floor_snap_length = settings.step_height


func _physics_process(delta: float) -> void:
	var grounded: bool = is_on_floor()
	var jumped: bool = false
	var jump_pressed: bool = _player_input.consume_jump()

	if not grounded:
		velocity.y -= _gravity * delta
	elif jump_pressed:
		velocity.y = settings.jump_velocity
		jumped = true

	# Collision zeros vertical speed, so keep the downward speed from before impact.
	var fall_speed: float = maxf(-velocity.y, 0.0)

	_apply_horizontal_velocity(delta, grounded and not jumped)
	_face_move_direction(delta)

	if grounded and not jumped:
		_try_step_up(delta)

	move_and_slide()

	# Only snap when walking off a stair tread; jumps and falls should land on their own.
	if grounded and not jumped:
		apply_floor_snap()

	var on_floor: bool = is_on_floor()
	if on_floor and not _was_on_floor:
		landed.emit(fall_speed)
	_was_on_floor = on_floor


func _apply_horizontal_velocity(delta: float, grounded: bool) -> void:
	var target_speed: float = settings.walk_speed
	if _player_input.sprinting:
		target_speed = settings.sprint_speed

	var target_velocity: Vector3 = _player_input.move_direction * target_speed
	var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var moving: bool = not _player_input.move_direction.is_zero_approx()

	if grounded:
		if moving:
			horizontal = horizontal.move_toward(target_velocity, settings.acceleration * delta)
		else:
			horizontal = horizontal.move_toward(Vector3.ZERO, settings.deceleration * delta)
	elif moving:
		horizontal = horizontal.move_toward(target_velocity, settings.acceleration * delta)

	velocity.x = horizontal.x
	velocity.z = horizontal.z


func _face_move_direction(delta: float) -> void:
	# Idle keeps the last heading so releasing input does not snap the model.
	if _player_input.move_direction.is_zero_approx():
		return

	var target_yaw: float = atan2(_player_input.move_direction.x, _player_input.move_direction.z)
	# Same exp weight as camera follow, so turn rate stays stable across tick rates.
	var weight: float = 1.0 - exp(-settings.turn_speed * delta)
	_visuals.rotation.y = lerp_angle(_visuals.rotation.y, target_yaw, weight)


func _try_step_up(delta: float) -> void:
	var motion: Vector3 = Vector3(velocity.x, 0.0, velocity.z) * delta
	if motion.is_zero_approx():
		return

	var start: Transform3D = global_transform
	# Already clear ahead, so this is not a ledge.
	if not test_move(start, motion, _step_collision):
		return

	var height_gain: float = _measure_step_height(start, motion)
	if height_gain > 0.0:
		global_position.y += height_gain


func _measure_step_height(start: Transform3D, motion: Vector3) -> float:
	var step_up: Vector3 = Vector3(0.0, settings.step_height, 0.0)
	if test_move(start, step_up, _step_collision):
		return 0.0

	# Probe far enough to land on the tread; a single frame of motion only hits the lip.
	var probe: Vector3 = motion.normalized() * settings.step_probe_distance
	var raised: Transform3D = start.translated(step_up)
	# Still blocked after rising, so the obstacle is a wall, crate, or pillar.
	if test_move(raised, probe, _step_collision):
		return 0.0

	var stepped: Transform3D = raised.translated(probe)
	var step_down: Vector3 = Vector3(0.0, -settings.step_height, 0.0)
	if not test_move(stepped, step_down, _step_collision):
		return 0.0

	var landing_normal: Vector3 = _step_collision.get_normal()
	if landing_normal.angle_to(up_direction) > floor_max_angle:
		return 0.0

	var height_gain: float = settings.step_height + _step_collision.get_travel().y
	if height_gain <= 0.0 or height_gain > settings.step_height:
		return 0.0

	return height_gain
