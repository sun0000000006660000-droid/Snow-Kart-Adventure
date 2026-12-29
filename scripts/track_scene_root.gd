extends "res://scripts/track_builder.gd"
@export var assigned_track_index: int = 0
@export var auto_build_on_ready: bool = true
func _ready() -> void:
	if auto_build_on_ready:
		build(assigned_track_index)
