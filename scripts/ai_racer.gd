class_name AIRacer
extends Node
var kart: KartPhysics
var player_kart: KartPhysics
var skill_factor: float = 1.0
var preferred_lane: float = 0.0
var lane_timer: float = 2.0
var mistake_timer: float = 6.0
var mistake_active: float = 0.0
var stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
func setup(k: KartPhysics, p_kart: KartPhysics, difficulty: int, slot_index: int) -> void:
	kart = k
	player_kart = p_kart
	var diff_mult: = 0.88
	match difficulty:
		GameState.Difficulty.EASY:
			diff_mult = 0.82
		GameState.Difficulty.MEDIUM:
			diff_mult = 0.96
		GameState.Difficulty.HARD:
			diff_mult = 1.07
	var slot_offsets: = [0.03, -0.02, -0.06]
	skill_factor = diff_mult + slot_offsets[slot_index % slot_offsets.size()]
	preferred_lane = [-3.0, 0.0, 3.0][slot_index % 3]
	kart.max_speed *= skill_factor
	mistake_timer = randf_range(7.0, 14.0)
	_last_pos = kart.global_position
func _process(delta: float) -> void:
	if kart == null or kart.track_ref == null or not kart.controls_enabled:
		if kart != null:
			kart.throttle_input = 0.0
		return
	var tr = kart.track_ref
	var n: int = tr.get_point_count()
	var look_idx: int = (kart.spline_index + 5) % n
	var far_idx: int = (kart.spline_index + 10) % n
	lane_timer -= delta
	if lane_timer <= 0.0:
		lane_timer = randf_range(2.2, 4.8)
		var max_lane: = float(tr.get_half_width()) * 0.52
		preferred_lane = randf_range(-max_lane, max_lane)
	mistake_timer -= delta
	if mistake_timer <= 0.0:
		mistake_timer = randf_range(9.0, 17.0)
		mistake_active = randf_range(0.5, 1.0)
	if mistake_active > 0.0:
		mistake_active -= delta
	var sample: Dictionary = tr.get_sample(look_idx)
	var far_sample: Dictionary = tr.get_sample(far_idx)
	var target_pos: Vector3 = sample["pos"] + sample["right"] * preferred_lane
	var to_target: = target_pos - kart.global_position
	to_target.y = 0.0
	if to_target.length_squared() < 0.01:
		return
	var desired_yaw: = atan2(-to_target.x, -to_target.z)
	var angle_diff: = wrapf(desired_yaw - kart.heading_yaw, -PI, PI)
	var steer: = clampf(-angle_diff * 2.4, -1.0, 1.0)
	if mistake_active > 0.0:
		steer = clampf(steer + 0.35 * sin(mistake_active * 5.0), -1.0, 1.0)
	kart.steer_input = steer
	var cur_tan: Vector3 = tr.get_sample(kart.spline_index)["tangent"]
	var far_tan: Vector3 = far_sample["tangent"]
	var corner_dot: = cur_tan.dot(far_tan)
	var sharp_turn: = corner_dot < 0.86
	kart.throttle_input = 0.82 if sharp_turn else 1.0
	kart.brake_input = corner_dot < 0.62 and kart.forward_speed > 26.0
	kart.drift_input = sharp_turn and abs(angle_diff) > 0.32 and kart.forward_speed > 18.0
	kart.boost_input = (not sharp_turn) and kart.boost_fuel > 40.0 and randf() < 0.02
	if player_kart != null and not kart.finished:
		var prog_delta: = player_kart.race_progress - kart.race_progress
		var base_target: float = float(GameState.KARTS.get(kart.kart_id, GameState.KARTS["sun_striker"])["base_speed"]) * 0.94 * skill_factor
		if prog_delta > 16.0:
			kart.max_speed = base_target * 1.12
		elif prog_delta < -18.0:
			kart.max_speed = base_target * 0.88
		else:
			kart.max_speed = base_target
	if kart.global_position.distance_to(_last_pos) < 0.25:
		stuck_timer += delta
		if stuck_timer > 2.2:
			stuck_timer = 0.0
			kart.respawn_on_track()
	else:
		stuck_timer = 0.0
		_last_pos = kart.global_position
