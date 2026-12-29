extends Node
var shots_dir: = "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/60d0f581-8707-4080-8b16-805c92d8e562/scratch/shots_v2"
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var args: = OS.get_cmdline_user_args()
	var mode: = args[0] if args.size() > 0 else "verify"
	if mode == "shot":
		var scene_path: = args[1]
		var out_name: = args[2]
		var char_id: = args[3] if args.size() > 3 else "lachu"
		var track_idx: = int(args[4]) if args.size() > 4 else 0
		var cam_mode: = int(args[5]) if args.size() > 5 else 0
		var ctrl_mode: = int(args[6]) if args.size() > 6 else 0
		GameState.selected_character = char_id
		GameState.selected_kart = "moon_glide" if char_id == "ava" else "sun_striker"
		GameState.selected_track_index = track_idx
		GameState.camera_mode = cam_mode
		GameState.control_mode = ctrl_mode
		GameState.graphics_quality = 1
		var packed: PackedScene = load(scene_path)
		if packed != null:
			var inst: = packed.instantiate()
			add_child(inst)
		await _wait_frames(8)
		var img: = get_viewport().get_texture().get_image()
		if img != null:
			img.save_png(shots_dir + "/" + out_name + ".png")
			print("SAVED_SHOT: ", out_name, " size=", img.get_width(), "x", img.get_height())
		else:
			print("FAILED_SHOT: ", out_name)
		get_tree().quit(0)
	else:
		_run_full_verify()
func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame
func _run_full_verify() -> void:
	var all_ok: = true
	for i in range(10):
		var tdef: = TrackData.get_track(i)
		var packed: PackedScene = load(tdef["scene"])
		var t: = packed.instantiate()
		add_child(t)
		t.build(i)
		print("TRACK %02d OK: %s (pts=%d)" % [i + 1, tdef["name"], t.get_point_count()])
		t.queue_free()
	var kp: = KartPhysics.new()
	add_child(kp)
	kp.setup_kart("lachu", "sun_striker", "LACHU", true, null)
	kp.controls_enabled = true
	kp.throttle_input = 0.0
	GameState.speed_cap_kmh = 150
	for _s in range(90):
		kp._physics_process(1.0 / 60.0)
	var auto_spd: = kp.forward_speed
	print("AUTO_ACCEL_TEST: speed_after_1.5s=%.1f m/s (%d km/h)" % [auto_spd, kp.get_speed_kmh()])
	if auto_spd < 15.0:
		print("FAIL: Auto acceleration did not accelerate!")
		all_ok = false
	kp.brake_input = true
	for _s in range(60):
		kp._physics_process(1.0 / 60.0)
	print("BRAKE_TEST: speed_after_1s_brake=%.1f m/s" % kp.forward_speed)
	if kp.forward_speed >= auto_spd * 0.5:
		print("FAIL: Brake did not slow kart properly!")
		all_ok = false
	kp.brake_input = false
	var pre_boost: = kp.forward_speed
	kp.trigger_boost(1.0, 14.0)
	print("BOOST_TEST: pre=%.1f post=%.1f boost_timer=%.2f" % [pre_boost, kp.forward_speed, kp.boost_timer])
	if kp.boost_timer <= 0.0 or kp.forward_speed <= pre_boost:
		print("FAIL: Boost did not engage!")
		all_ok = false
	var cal: = PlayerController.calibrate_neutral_tilt()
	print("SENSOR_FALLBACK_OK: has_sensor=%s msg=%s" % [str(PlayerController.has_motion_sensor()), cal["message"]])
	kp.queue_free()
	GameState.control_mode = 1
	GameState.tilt_sensitivity = 1.85
	GameState.tilt_dead_zone = 0.14
	GameState.tilt_invert = true
	GameState.speed_cap_kmh = 135
	GameState.camera_mode = 1
	SaveManager.save_game()
	SaveManager.load_game()
	var saved_ok: bool = (GameState.control_mode == 1 and abs(GameState.tilt_sensitivity - 1.85) < 0.01 and abs(GameState.tilt_dead_zone - 0.14) < 0.01 and GameState.tilt_invert == true and GameState.speed_cap_kmh == 135 and GameState.camera_mode == 1)
	print("SETTINGS_SAVE_OK=", saved_ok)
	if not saved_ok:
		all_ok = false
	GameState.control_mode = 0
	GameState.tilt_sensitivity = 1.25
	GameState.tilt_dead_zone = 0.08
	GameState.tilt_invert = false
	GameState.speed_cap_kmh = 150
	GameState.camera_mode = 0
	SaveManager.save_game()
	print("VERIFY_V2_RESULT=", "PASS" if all_ok else "FAIL")
	get_tree().quit(0 if all_ok else 1)
