extends GutTest

var _settings: PlayerSettings


func before_each() -> void:
	_settings = load("res://player/player_settings.tres") as PlayerSettings


func test_player_settings_values_match_defaults() -> void:
	assert_not_null(_settings)
	assert_eq(_settings.walk_speed, 4.0)
	assert_eq(_settings.sprint_speed, 6.0)
	assert_eq(_settings.acceleration, 21.0)
	assert_eq(_settings.deceleration, 27.0)
	assert_eq(_settings.jump_velocity, 4.5)
	assert_eq(_settings.step_height, 0.3)
	assert_eq(_settings.step_probe_distance, 0.5)
	assert_eq(_settings.turn_speed, 12.0)


func test_sprint_speed_is_faster_than_walk_speed() -> void:
	assert_not_null(_settings)
	assert_gt(_settings.sprint_speed, _settings.walk_speed)


func test_player_speeds_accelerations_and_lengths_are_positive() -> void:
	assert_not_null(_settings)
	assert_gt(_settings.walk_speed, 0.0)
	assert_gt(_settings.sprint_speed, 0.0)
	assert_gt(_settings.acceleration, 0.0)
	assert_gt(_settings.deceleration, 0.0)
	assert_gt(_settings.jump_velocity, 0.0)
	assert_gt(_settings.step_height, 0.0)
	assert_gt(_settings.step_probe_distance, 0.0)
	assert_gt(_settings.turn_speed, 0.0)
