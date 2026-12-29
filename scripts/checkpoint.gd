class_name Checkpoint
extends Node3D
var index: int = 0
var spline_index: int = 0
var respawn_transform: Transform3D
func setup(cp_idx: int, sp_idx: int, pos: Vector3, fwd: Vector3) -> void:
	index = cp_idx
	spline_index = sp_idx
	position = pos
	var yaw: = atan2(-fwd.x, -fwd.z)
	respawn_transform = Transform3D(Basis(Vector3.UP, yaw), pos + Vector3(0, 1.0, 0))
