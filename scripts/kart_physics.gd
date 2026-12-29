class_name KartPhysics
extends CharacterBody3D
signal drifted()
signal jumped()
signal boosted()
signal coin_collected(amount: int)
signal crystal_collected(amount: int)
signal collided(strength: float)
@export var racer_name: String = "LACHU"
@export var char_id: String = "lachu"
@export var kart_id: String = "sun_striker"
@export var is_player: bool = false
@export var dot_color: Color = Color(1.0, 0.8, 0.08)
var throttle_input: float = 0.0
var steer_input: float = 0.0
var brake_input: bool = false
var drift_input: bool = false
var boost_input: bool = false
var controls_enabled: bool = false
var max_speed: float = 38.0
var accel: float = 23.0
var handling: float = 2.5
var braking: float = 28.0
var boost_capacity: float = 100.0
var ice_grip: float = 1.0
var forward_speed: float = 0.0
var lateral_vel: float = 0.0
var vertical_vel: float = 0.0
var is_grounded: bool = true
var is_drifting: bool = false
var drift_dir: float = 0.0
var drift_charge: float = 0.0
var drift_tier: int = 0
var boost_fuel: float = 65.0
var boost_timer: float = 0.0
var spin_out_timer: float = 0.0
var air_time: float = 0.0
var heading_yaw: float = 0.0
var surface_normal: Vector3 = Vector3.UP
var track_ref: Node = null
var lap: int = 1
var max_laps: int = 2
var next_checkpoint: int = 1
var spline_index: int = 0
var race_progress: float = 0.0
var finished: bool = false
var finish_time: float = 0.0
var current_lap_start: float = 0.0
var best_lap_time: float = 9999.0
var coins_collected: int = 0
var crystals_collected: int = 0
var drift_count: int = 0
var jump_count: int = 0
var distance_traveled: float = 0.0
var hits_taken: int = 0
var visual_refs: Dictionary = { }
var snow_fx: SnowFX
var _wheel_angle: float = 0.0
var _chassis_pitch: float = 0.0
var _chassis_roll: float = 0.0
var _susp_bounce: float = 0.0
var _smoothed_steer: float = 0.0
var _slope_grade: float = 0.0
func setup_kart(c_id: String, k_id: String, r_name: String, player_flag: bool, track_node: Node, marks_container: Node3D = null, paint_col: Color = Color(-1, -1, -1), wheel_style: Dictionary = { }, fx_color: Color = Color(0.92, 0.96, 1.0), show_pet: bool = false) -> void:
	char_id = c_id
	kart_id = k_id
	racer_name = r_name
	is_player = player_flag
	track_ref = track_node
	var col: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(1.85, 1.15, 2.55)
	col.shape = bs
	col.position = Vector3(0, 0.65, 0)
	add_child(col)
	collision_layer = 2
	collision_mask = 2 | 4
	var stats: Dictionary = GameState.get_effective_kart_stats(k_id) if is_player else _ai_stats(k_id)
	max_speed = float(stats["max_speed"])
	accel = float(stats["accel"])
	handling = float(stats["handling"])
	braking = float(stats["braking"])
	boost_capacity = float(stats["boost_capacity"])
	boost_fuel = boost_capacity * 0.65
	visual_refs = ModelBuilder.build_kart(char_id, kart_id, paint_col, wheel_style, show_pet)
	add_child(visual_refs["root"])
	snow_fx = SnowFX.new()
	add_child(snow_fx)
	snow_fx.setup(fx_color, marks_container)
func _ai_stats(k_id: String) -> Dictionary:
	var k: Dictionary = GameState.KARTS.get(k_id, GameState.KARTS["sun_striker"])
	return { "max_speed": float(k["base_speed"]) * 0.94, "accel": float(k["base_accel"]) * 0.95, "handling": float(k["base_handling"]), "braking": float(k["base_braking"]), "boost_capacity": float(k["base_boost"]), }
func trigger_boost(duration: float = 1.1, bonus_speed: float = 14.0) -> void:
	boost_timer = max(boost_timer, duration)
	forward_speed = max(forward_speed, max_speed + bonus_speed * 0.6)
	boosted.emit()
	if is_player:
		AudioManager.play_sfx("boost")
		TelegramBridge.trigger_haptic("medium")
func trigger_jump(jump_force: float = 14.0) -> void:
	if is_grounded:
		vertical_vel = jump_force
		is_grounded = false
		jump_count += 1
		jumped.emit()
		if is_player:
			AudioManager.play_sfx("jump")
func apply_hazard_hit() -> void:
	if spin_out_timer > 0.0:
		return
	spin_out_timer = 0.65
	forward_speed *= 0.42
	hits_taken += 1
	_susp_bounce = 0.25
	collided.emit(1.0)
	if is_player:
		AudioManager.play_sfx("collision")
		TelegramBridge.trigger_haptic("heavy")
func add_coin(amount: int = 1) -> void:
	coins_collected += amount
	boost_fuel = min(boost_capacity, boost_fuel + 8.0)
	coin_collected.emit(amount)
	if is_player:
		AudioManager.play_sfx("coin")
func add_crystal(amount: int = 1) -> void:
	crystals_collected += amount
	boost_fuel = min(boost_capacity, boost_fuel + 28.0)
	crystal_collected.emit(amount)
	if is_player:
		AudioManager.play_sfx("crystal")
		TelegramBridge.trigger_haptic("light")
func get_speed_kmh() -> int:
	return int(abs(forward_speed) * 3.6)
func get_boost_ratio() -> float:
	if boost_capacity <= 0.0:
		return 0.0
	return clampf(boost_fuel / boost_capacity, 0.0, 1.0)
func respawn_on_track() -> void:
	if track_ref == null:
		return
	var sample: Dictionary = track_ref.get_sample(spline_index)
	global_position = sample["pos"] + Vector3(0, 1.0, 0)
	var fwd: Vector3 = sample["tangent"]
	heading_yaw = atan2(-fwd.x, -fwd.z)
	forward_speed = max(forward_speed * 0.4, 8.0)
	lateral_vel = 0.0
	vertical_vel = 0.0
	is_grounded = true
	spin_out_timer = 0.0
	is_drifting = false
func _physics_process(delta: float) -> void:
	if spin_out_timer > 0.0:
		spin_out_timer = max(0.0, spin_out_timer - delta)
	if controls_enabled and boost_input and boost_fuel >= 18.0 and boost_timer <= 0.15:
		boost_fuel = max(0.0, boost_fuel - 26.0)
		trigger_boost(1.05, 13.0)
	if boost_timer > 0.0:
		boost_timer = max(0.0, boost_timer - delta)
	var base_cap: float = max_speed
	if is_player:
		var setting_cap: float = GameState.get_speed_cap_ms()
		var upgrade_bonus: float = max(0.0, max_speed - 37.0) * 0.45
		base_cap = min(max_speed + 8.0, setting_cap + upgrade_bonus)
	var downhill_bonus: float = clampf(_slope_grade * 26.0, -4.5, 9.0)
	var eff_max: float = base_cap + downhill_bonus + (13.5 if boost_timer > 0.0 else 0.0)
	var spd_ratio: float = clampf(abs(forward_speed) / max(1.0, base_cap), 0.0, 1.0)
	var torque_curve: float = lerp(1.22, 0.58, spd_ratio)
	var eff_accel: float = accel * torque_curve * (1.45 if boost_timer > 0.0 else 1.0)
	var grip: float = ice_grip
	var target_steer: float = steer_input if controls_enabled else 0.0
	var steer_resp: float = 9.5 if abs(target_steer) > abs(_smoothed_steer) else 7.2
	if is_player:
		steer_resp = 4.5 if abs(target_steer) > abs(_smoothed_steer) else 11.0
		if target_steer * _smoothed_steer < 0.0:
			steer_resp = 11.0
	_smoothed_steer = lerp(_smoothed_steer, target_steer, min(1.0, delta * steer_resp))
	var sharp_natural_drift: bool = not is_player and controls_enabled and is_grounded and forward_speed > 26.0 and abs(_smoothed_steer) > 0.88
	var wants_drift: bool = controls_enabled and (drift_input or sharp_natural_drift) and is_grounded and forward_speed > 14.0
	if wants_drift and not is_drifting and abs(_smoothed_steer) > 0.18:
		is_drifting = true
		drift_dir = sign(_smoothed_steer)
		drift_charge = 0.0
		drift_tier = 0
		drift_count += 1
		drifted.emit()
		if is_player:
			AudioManager.play_sfx("drift")
	elif is_drifting and (not wants_drift or forward_speed < 10.0):
		if drift_tier >= 2:
			trigger_boost(1.25, 14.0)
		elif drift_tier == 1:
			trigger_boost(0.7, 9.0)
		is_drifting = false
		drift_charge = 0.0
		drift_tier = 0
	if is_drifting:
		drift_charge += delta * (1.0 + abs(_smoothed_steer) * 0.45)
		boost_fuel = min(boost_capacity, boost_fuel + delta * 12.0)
		if drift_charge > 1.55:
			drift_tier = 2
		elif drift_charge > 0.7:
			drift_tier = 1
	var t_in: float = throttle_input if controls_enabled else 0.0
	if is_player and controls_enabled and not brake_input:
		t_in = 1.0
	if spin_out_timer > 0.0:
		t_in *= 0.25
	if controls_enabled and is_grounded:
		forward_speed += _slope_grade * 14.0 * delta
	if brake_input and controls_enabled:
		if forward_speed > 2.5:
			forward_speed = move_toward(forward_speed, 0.0, braking * delta)
		else:
			forward_speed = move_toward(forward_speed, -12.0, accel * 0.65 * delta)
	elif t_in > 0.05:
		forward_speed = move_toward(forward_speed, eff_max * t_in, eff_accel * delta)
	elif t_in < -0.05:
		forward_speed = move_toward(forward_speed, -11.0, accel * 0.65 * delta)
	else:
		var drag: float = 10.0 if is_grounded else 2.2
		forward_speed = move_toward(forward_speed, 0.0, drag * delta)
	var low_speed_ramp: float = clampf(abs(forward_speed) / 8.0, 0.28, 1.0)
	var high_speed_damp: float = lerp(1.0, 0.74, clampf(abs(forward_speed) / 48.0, 0.0, 1.0))
	var speed_factor: float = low_speed_ramp * high_speed_damp
	if forward_speed < -0.5:
		speed_factor *= -1.0
	var steer_val: float = _smoothed_steer
	var turn_rate: float = handling * (0.7 if not is_grounded else 1.0)
	if is_player:
		turn_rate *= 0.82
	if is_drifting:
		var drift_steer: float = drift_dir * 0.74 + steer_val * 0.62
		heading_yaw -= drift_steer * turn_rate * 1.12 * delta
		lateral_vel = move_toward(lateral_vel, -drift_dir * clampf(forward_speed * 0.26, 2.8, 9.2), 20.0 * delta)
	else:
		heading_yaw -= steer_val * turn_rate * speed_factor * delta
		var corner_slip: float = -steer_val * clampf(forward_speed * 0.11, 0.0, 4.2) / max(0.55, grip)
		if is_player:
			corner_slip *= 0.4
		var lat_damp: float = 10.5 * grip if is_grounded else 1.5
		lateral_vel = move_toward(lateral_vel, corner_slip, lat_damp * delta)
	if is_player and controls_enabled and is_grounded and not is_drifting and forward_speed > 3.0 and track_ref != null:
		_apply_steer_assist(delta)
	var fwd: = Vector3(-sin(heading_yaw), 0.0, -cos(heading_yaw))
	var right: = Vector3(cos(heading_yaw), 0.0, -sin(heading_yaw))
	var horiz_vel: = fwd * forward_speed + right * lateral_vel
	var prev_pos: = global_position
	velocity = Vector3(horiz_vel.x, 0.0, horiz_vel.z)
	move_and_slide()
	for i in range(get_slide_collision_count()):
		var c: = get_slide_collision(i)
		var collider: = c.get_collider()
		if collider is KartPhysics:
			var push_dir: Vector3 = (global_position - collider.global_position)
			push_dir.y = 0.0
			if push_dir.length_squared() > 0.001:
				push_dir = push_dir.normalized()
				global_position += push_dir * 0.35
				collider.global_position -= push_dir * 0.25
				lateral_vel += right.dot(push_dir) * 5.0
				collided.emit(0.45)
				if is_player:
					AudioManager.play_sfx("collision")
	if track_ref != null:
		var closest: Dictionary = track_ref.find_closest_point(global_position, spline_index)
		spline_index = int(closest["index"])
		var t_pos: Vector3 = closest["pos"]
		var t_right: Vector3 = closest["right"]
		var t_fwd: Vector3 = closest["tangent"]
		var t_normal: Vector3 = closest["normal"]
		var half_w: float = float(closest["half_width"])
		var lat_offset: float = float(closest["lateral"])
		var safety_lat: float = half_w + (5.0 if is_player else 32.0)
		if abs(lat_offset) > safety_lat:
			var sign_l: float = sign(lat_offset)
			var clamped_pos: Vector3 = t_pos + t_right * (sign_l * safety_lat)
			global_position.x = clamped_pos.x
			global_position.z = clamped_pos.z
			var guide_yaw: = atan2(-t_fwd.x, -t_fwd.z)
			heading_yaw = lerp_angle(heading_yaw, guide_yaw, delta * 3.0)
		var ground_y: float = t_pos.y
		var ramp_boost: = float(track_ref.query_ramp_height(spline_index, lat_offset))
		if ramp_boost > 0.0:
			ground_y += ramp_boost
			if is_grounded and forward_speed > 14.0 and ramp_boost > 1.25:
				trigger_jump(clampf(forward_speed * 0.42, 11.5, 17.5))
		if is_grounded and track_ref.is_on_boost_pad(spline_index, lat_offset):
			if boost_timer < 0.5:
				trigger_boost(1.25, 16.0)
		if not is_grounded:
			vertical_vel -= 30.0 * delta
			global_position.y += vertical_vel * delta
			air_time += delta
			if global_position.y <= ground_y:
				global_position.y = ground_y
				if vertical_vel < -6.0:
					_susp_bounce = clampf(abs(vertical_vel) * 0.015, 0.08, 0.24)
				vertical_vel = 0.0
				is_grounded = true
				air_time = 0.0
		else:
			if global_position.y > ground_y + 1.1:
				is_grounded = false
			else:
				global_position.y = lerp(global_position.y, ground_y, min(1.0, delta * 22.0))
				vertical_vel = 0.0
		surface_normal = surface_normal.lerp(t_normal if is_grounded else Vector3.UP, min(1.0, delta * 10.0)).normalized()
		_slope_grade = lerp(_slope_grade, clampf(-t_fwd.y, -0.45, 0.45), min(1.0, delta * 6.0))
		var seg_count: int = int(track_ref.get_point_count())
		race_progress = float(lap - 1) * float(seg_count) + float(spline_index)
		if global_position.y < t_pos.y - 24.0:
			respawn_on_track()
	else:
		global_position.y = 0.0
		_slope_grade = 0.0
	distance_traveled += global_position.distance_to(prev_pos)
	var target_up: = surface_normal
	var yaw_fwd: = Vector3(-sin(heading_yaw), 0.0, -cos(heading_yaw))
	var slope_right: = yaw_fwd.cross(target_up).normalized()
	if slope_right.length_squared() < 0.001:
		slope_right = Vector3.RIGHT
	var slope_fwd: = target_up.cross(slope_right).normalized()
	var target_basis: = Basis(slope_right, target_up, -slope_fwd).orthonormalized()
	basis = basis.slerp(target_basis, min(1.0, delta * 12.0))
	_update_visuals(delta, _smoothed_steer)
	if snow_fx != null:
		snow_fx.update_fx(delta, is_grounded, abs(forward_speed), is_drifting or (abs(_smoothed_steer) > 0.72 and forward_speed > 20.0), drift_tier, boost_timer > 0.0, global_transform)
func _apply_steer_assist(delta: float) -> void:
	var here: Dictionary = track_ref.get_sample(spline_index)
	var here_pos: Vector3 = here["pos"]
	var target: Vector3 = here_pos
	for step in range(1, 40):
		var ahead: Dictionary = track_ref.get_sample(spline_index + step)
		target = ahead["pos"]
		if Vector2(target.x - global_position.x, target.z - global_position.z).length() >= 18.0:
			break
	var desired: float = atan2(-(target.x - global_position.x), -(target.z - global_position.z))
	var diff: float = angle_difference(heading_yaw, desired)
	if absf(diff) > 2.0:
		return
	var strength: float = lerpf(1.7, 0.3, clampf(absf(steer_input), 0.0, 1.0))
	var right_dir: Vector3 = here["right"]
	var half_w: float = float(track_ref.get_half_width())
	if absf((global_position - here_pos).dot(right_dir)) > half_w * 0.75:
		strength += 1.2
	heading_yaw += clampf(diff * strength * delta, -1.4 * delta, 1.4 * delta)
func _update_visuals(delta: float, steer_val: float) -> void:
	if visual_refs.is_empty():
		return
	var chassis: Node3D = visual_refs["chassis"]
	_susp_bounce = lerp(_susp_bounce, 0.0, min(1.0, delta * 10.0))
	var target_roll: = steer_val * 6.5 + (drift_dir * 7.5 if is_drifting else 0.0)
	var target_pitch: = (4.5 if boost_timer > 0.0 else(-3.0 if brake_input else 0.0)) + (spin_out_timer * 8.0)
	_chassis_roll = lerp(_chassis_roll, target_roll, min(1.0, delta * 9.0))
	_chassis_pitch = lerp(_chassis_pitch, target_pitch, min(1.0, delta * 9.0))
	chassis.position.y = -_susp_bounce + sin(_wheel_angle * 0.5) * 0.012 * clampf(abs(forward_speed) / 20.0, 0.0, 1.0)
	chassis.rotation_degrees = Vector3(_chassis_pitch, (sin(spin_out_timer * 20.0) * 140.0 if spin_out_timer > 0.0 else 0.0), _chassis_roll)
	_wheel_angle += forward_speed * delta * 2.4
	for spin_node in visual_refs["wheel_spins"]:
		spin_node.rotation.x = -_wheel_angle
	for fp in visual_refs["front_pivots"]:
		fp.rotation.y = lerp(fp.rotation.y, -steer_val * 0.42, min(1.0, delta * 14.0))
	var sw: Node3D = visual_refs["steer_wheel"]
	sw.rotation.y = lerp(sw.rotation.y, -steer_val * 0.65, min(1.0, delta * 14.0))
	var hp: Node3D = visual_refs["hair_pivot"]
	hp.rotation_degrees.z = lerp(hp.rotation_degrees.z, steer_val * 10.0 + (drift_dir * 8.0 if is_drifting else 0.0), min(1.0, delta * 8.0))
	hp.rotation_degrees.x = lerp(hp.rotation_degrees.x, clampf(forward_speed * 0.45, 0.0, 16.0), min(1.0, delta * 6.0))
	for fm in visual_refs["flames"]:
		fm.visible = boost_timer > 0.0
		if fm.visible:
			var sc: = 0.85 + randf() * 0.55
			fm.scale = Vector3(1.0, sc, 1.0)
	var bb: MeshInstance3D = visual_refs["brake_bar"]
	var bm: StandardMaterial3D = bb.material_override
	if bm != null:
		bm.emission_energy_multiplier = 4.5 if brake_input else 1.8
