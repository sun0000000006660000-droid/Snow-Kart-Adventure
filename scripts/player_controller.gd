class_name PlayerController
extends Node
var kart: KartPhysics
var mobile_controls: Node = null
var sensor_available: bool = false
var current_raw_tilt: float = 0.0
var current_steer_output: float = 0.0
var _smooth_tilt: float = 0.0
func setup(k: KartPhysics, mc: Node = null) -> void:
	kart = k
	mobile_controls = mc
	_probe_sensor()
func _probe_sensor() -> void:
	var acc: = Input.get_accelerometer()
	var grav: = Input.get_gravity()
	sensor_available = (acc.length_squared() > 0.25) or (grav.length_squared() > 0.25)
static func read_raw_tilt_axis() -> float:
	var v: = Input.get_gravity()
	if v.length_squared() < 0.25:
		v = Input.get_accelerometer()
	if v.length_squared() < 0.25:
		return 0.0
	var g: = v.normalized()
	var orient: = DisplayServer.screen_get_orientation()
	match orient:
		DisplayServer.SCREEN_REVERSE_LANDSCAPE:
			return clampf(-g.y, -1.0, 1.0)
		DisplayServer.SCREEN_PORTRAIT, DisplayServer.SCREEN_REVERSE_PORTRAIT:
			return clampf(-g.x, -1.0, 1.0)
		_:
			return clampf(g.y, -1.0, 1.0)
static func has_motion_sensor() -> bool:
	return Input.get_gravity().length_squared() > 0.25 or Input.get_accelerometer().length_squared() > 0.25
static func calibrate_neutral_tilt() -> Dictionary:
	if not has_motion_sensor():
		return { "ok": false, "offset": GameState.tilt_calibration_offset, "message": "No motion sensor detected — using touch/keyboard fallback.", }
	var raw: = read_raw_tilt_axis()
	GameState.tilt_calibration_offset = clampf(raw, -0.6, 0.6)
	SaveManager.save_game()
	return { "ok": true, "offset": GameState.tilt_calibration_offset, "message": "Calibrated! (offset %+.2f)" % GameState.tilt_calibration_offset, }
func _process(delta: float) -> void:
	if kart == null:
		return
	_probe_sensor()
	var kb_steer: = 0.0
	var touch_steer: = 0.0
	var brake: = false
	var drift: = false
	var boost: = false
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb_steer -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb_steer += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		brake = true
	if Input.is_key_pressed(KEY_SPACE):
		drift = true
	if Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_E):
		boost = true
	if mobile_controls != null:
		if mobile_controls.left_pressed:
			touch_steer -= 1.0
		if mobile_controls.right_pressed:
			touch_steer += 1.0
		if mobile_controls.brake_pressed:
			brake = true
		if mobile_controls.drift_pressed:
			drift = true
		if mobile_controls.boost_pressed:
			boost = true
	var tilt_steer: = 0.0
	if GameState.control_mode == 0 and sensor_available:
		current_raw_tilt = read_raw_tilt_axis()
		var centered: = current_raw_tilt - GameState.tilt_calibration_offset
		if GameState.tilt_invert:
			centered = -centered
		var dz: float = GameState.tilt_dead_zone
		var abs_c: float = abs(centered)
		if abs_c > dz:
			var scaled: float = (abs_c - dz) / max(0.05, 0.52 - dz)
			tilt_steer = sign(centered) * clampf(scaled * GameState.tilt_sensitivity, 0.0, 1.0)
		_smooth_tilt = lerp(_smooth_tilt, tilt_steer, min(1.0, delta * 11.0))
	else:
		current_raw_tilt = 0.0
		_smooth_tilt = lerp(_smooth_tilt, 0.0, min(1.0, delta * 12.0))
	var final_steer: = _smooth_tilt
	if abs(touch_steer) > 0.01:
		final_steer = touch_steer
	elif abs(kb_steer) > 0.01:
		final_steer = kb_steer
	final_steer = clampf(final_steer, -1.0, 1.0)
	current_steer_output = final_steer
	var throttle: = 0.0 if brake else 1.0
	kart.steer_input = final_steer
	kart.throttle_input = throttle
	kart.brake_input = brake
	kart.drift_input = drift
	kart.boost_input = boost
	if mobile_controls != null:
		mobile_controls.update_tilt_indicator(final_steer, GameState.control_mode == 0, sensor_available)
	if kart.is_player:
		var active: bool = kart.controls_enabled and not get_tree().paused
		var spd_ratio: = clampf(abs(kart.forward_speed) / max(1.0, kart.max_speed), 0.0, 1.3)
		AudioManager.update_engine(spd_ratio, active)
		var sliding: bool = active and kart.is_grounded and abs(kart.forward_speed) > 12.0 and (kart.is_drifting or kart.brake_input)
		AudioManager.update_drift(sliding)
