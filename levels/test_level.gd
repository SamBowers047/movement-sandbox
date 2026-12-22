extends Node3D

@export var player: Player


func _ready() -> void:
	# Temporary: print landings so the new signal can be checked in the Output panel.
	player.landed.connect(_on_player_landed)


func _on_player_landed(fall_speed: float) -> void:
	print("landed: ", fall_speed)
