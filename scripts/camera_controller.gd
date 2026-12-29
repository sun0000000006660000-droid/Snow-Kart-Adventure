class_name CameraController
extends Camera3D
var target: KartPhysics = null
var camera_mode: int = 0
var orbit_mode: bool = false
var _orbit_angle: float = 0.0
var _smooth_yaw: float = 0.0
func setup(k: KartPhysics) -> void:
	target = k
	camera_mode = clampi(GameState.camera_mode, 0, 1)
	fov = 68.0
	far = 900.0
	near = 0.12
	if target != null:
		_smooth_yaw = target.heading_yaw
		var fwd: = Vector3(-sin(_smooth_yaw), 0.0, -cos(_smooth_yaw))
		global_position = target.global_position - fwd * 7.6 + Vector3(0, 3.6, 0)
		look_at(target.global_position + fwd * 8.0 + Vector3(0, 1.15, 0), Vector3.UP)
	_apply_driver_head_visibility()
func toggle_mode() -> int:
	camera_mode = 1 - camera_mode
	GameState.camera_mode = camera_mode
	SaveManager.save_game()
	_apply_driver_head_visibility()
	return camera_mode
func get_mode_label() -> String:
	return "POV" if camera_mode == 1 else "CHASE"
func _apply_driver_head_visibility() -> void:
	if target == null or target.visual_refs.is_empty():
		return
	var show_head: = (camera_mode == 0) or orbit_mode
	if target.visual_refs.has("driver_head") and target.visual_refs["driver_head"] != null:
		target.visual_refs["driver_head"].visible = show_head
	if target.visual_refs.has("hair_pivot") and target.visual_refs["hair_pivot"] != null:
		target.visual_refs["hair_pivot"].visible = show_head
func _process(delta: float) -> void:
	if target == null:
		return
	if orbit_mode:
		_apply_driver_head_visibility()
		_orbit_angle += delta * 0.65
		var off: = Vector3(sin(_orbit_angle) * 6.8, 2.8, cos(_orbit_angle) * 6.8)
		global_position = global_position.lerp(target.global_position + off, min(1.0, delta * 5.0))
		look_at(target.global_position + Vector3(0, 1.1, 0), Vector3.UP)
		return
	if camera_mode == 1:
		var basis_t: = target.global_transform.basis.orthonormalized()
		var pov_pos: = target.global_position + basis_t * Vector3(0.0, 1.42, 0.06)
		if target.boost_timer > 0.0:
			pov_pos += Vector3(randf_range(-0.04, 0.04), randf_range(-0.03, 0.03), 0.0)
		global_position = pov_pos
		var look_target: = target.global_position + basis_t * Vector3(target.drift_dir * 0.45, 0.96, -14.0)
		look_at(look_target, target.surface_normal.lerp(Vector3.UP, 0.65).normalized())
		var pov_fov: = 76.0 + clampf(abs(target.forward_speed) / 45.0, 0.0, 1.0) * 14.0 + (9.0 if target.boost_timer > 0.0 else 0.0)
		fov = lerp(fov, pov_fov, min(1.0, delta * 7.0))
		return
	_smooth_yaw = lerp_angle(_smooth_yaw, target.heading_yaw, min(1.0, delta * 7.5))
	var fwd: = Vector3(-sin(_smooth_yaw), 0.0, -cos(_smooth_yaw))
	var right: = Vector3(cos(_smooth_yaw), 0.0, -sin(_smooth_yaw))
	var dist: = 7.2
	var height: = 3.45
	var look_ahead: = 9.5
	var side_swing: = target.drift_dir * 0.65 if target.is_drifting else 0.0
	var desired_pos: = target.global_position - fwd * dist + Vector3(0, height, 0) + right * side_swing
	if target.boost_timer > 0.0:
		desired_pos += Vector3(randf_range(-0.08, 0.08), randf_range(-0.06, 0.06), 0.0)
	global_position = global_position.lerp(desired_pos, min(1.0, delta * 11.0))
	var look_pos: = target.global_position + fwd * look_ahead + Vector3(0, 1.2, 0)
	look_at(look_pos, Vector3.UP)
	var target_fov: = 68.0 + clampf(abs(target.forward_speed) / 45.0, 0.0, 1.0) * 12.0 + (8.5 if target.boost_timer > 0.0 else 0.0)
	fov = lerp(fov, target_fov, min(1.0, delta * 6.0))
