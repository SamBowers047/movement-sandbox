extends GutTest

var _settings: CameraSettings


func before_each() -> void:
	_settings = load("res://player/camera_settings.tres") as CameraSettings


func test_camera_settings_values_match_defaults() -> void:
	assert_not_null(_settings)
	assert_eq(_settings.mouse_sensitivity, 0.12)
	assert_eq(_settings.stick_turn_speed, 180.0)
	assert_eq(_settings.pitch_min, -60.0)
	assert_eq(_settings.pitch_max, 30.0)
	assert_eq(_settings.follow_height, 1.5)
	assert_eq(_settings.follow_smoothing, 12.0)
	assert_eq(_settings.arm_length, 4.0)
	assert_eq(_settings.arm_margin, 0.2)


func test_pitch_min_is_below_pitch_max() -> void:
	assert_not_null(_settings)
	assert_lt(_settings.pitch_min, _settings.pitch_max)


func test_camera_speeds_and_lengths_are_positive() -> void:
	assert_not_null(_settings)
	assert_gt(_settings.mouse_sensitivity, 0.0)
	assert_gt(_settings.stick_turn_speed, 0.0)
	assert_gt(_settings.follow_height, 0.0)
	assert_gt(_settings.follow_smoothing, 0.0)
	assert_gt(_settings.arm_length, 0.0)
	assert_gt(_settings.arm_margin, 0.0)
