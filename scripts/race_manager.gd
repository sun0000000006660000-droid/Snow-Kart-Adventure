extends Node3D
var track: TrackBuilder
var racers: Array = []
var player_kart: KartPhysics
var cam: CameraController
var mobile_controls: MobileControls
var hud_layer: CanvasLayer
var lbl_pos: Label
var lbl_lap: Label
var lbl_coins: Label
var lbl_crystals: Label
var lbl_speed: Label
var lbl_countdown: Label
var lbl_timer: Label
var lbl_mode_badge: Label
var minimap: MinimapRenderer
var pause_panel: PanelContainer
var race_started: bool = false
var race_finished: bool = false
var countdown_timer: float = 3.2
var last_count_int: int = 4
var race_elapsed: float = 0.0
var total_laps: int = 2
var survival_timer: float = 60.0
var finish_order: Array = []
func _ready() -> void:
	var t_idx: = GameState.selected_track_index
	var t_def: = TrackData.get_track(t_idx)
	total_laps = int(t_def["laps"])
	var packed: PackedScene = load(str(t_def["scene"]))
	track = packed.instantiate()
	track.assigned_track_index = t_idx
	track.auto_build_on_ready = false
	add_child(track)
	track.build(t_idx)
	_spawn_racers()
	track.spawn_collectibles(racers)
	cam = CameraController.new()
	add_child(cam)
	cam.setup(player_kart)
	_build_hud(t_def)
	AudioManager.play_music("race")
	get_tree().set_auto_accept_quit(false)
func _spawn_racers() -> void:
	racers.clear()
	var t_idx: = GameState.selected_track_index
	var t_def: = TrackData.get_track(t_idx)
	var ice_g: = float(t_def["ice_grip"])
	var p_char: = GameState.selected_character
	var p_kart: = GameState.selected_kart
	var rivals: Array = []
	if p_char == "lachu":
		rivals = [{ "char": "ava", "kart": "moon_glide", "name": "AVA", "dot": Color(0.18, 0.56, 1.0) }, { "char": "kael", "kart": "frost_viper", "name": "KAEL", "dot": Color(0.95, 0.24, 0.28) }, { "char": "mira", "kart": "aurora_spark", "name": "MIRA", "dot": Color(0.1, 0.88, 0.78) },]
	elif p_char == "ava":
		rivals = [{ "char": "lachu", "kart": "sun_striker", "name": "LACHU", "dot": Color(1.0, 0.82, 0.12) }, { "char": "kael", "kart": "frost_viper", "name": "KAEL", "dot": Color(0.95, 0.24, 0.28) }, { "char": "mira", "kart": "aurora_spark", "name": "MIRA", "dot": Color(0.1, 0.88, 0.78) },]
	else:
		rivals = [{ "char": "lachu", "kart": "sun_striker", "name": "LACHU", "dot": Color(1.0, 0.82, 0.12) }, { "char": "ava", "kart": "moon_glide", "name": "AVA", "dot": Color(0.18, 0.56, 1.0) }, { "char": "kael", "kart": "frost_viper", "name": "KAEL", "dot": Color(0.95, 0.24, 0.28) },]
	var grid_specs: = [{ "idx": 1, "lat": -2.4, "is_player": true }, { "idx": 3, "lat": 3.0, "is_player": false, "r": 0 }, { "idx": 5, "lat": -2.6, "is_player": false, "r": 1 }, { "idx": 6, "lat": 2.6, "is_player": false, "r": 2 },]
	for gs in grid_specs:
		var sp_i: = int(gs["idx"])
		var s: Dictionary = track.get_sample(sp_i)
		var kp: = KartPhysics.new()
		kp.max_laps = total_laps
		kp.ice_grip = ice_g
		kp.spline_index = sp_i
		kp.next_checkpoint = 1
		var is_p: = bool(gs["is_player"])
		if is_p:
			var p_paint: = GameState.get_kart_paint_color(p_kart)
			var p_wheels: = GameState.get_wheel_style(p_kart)
			var p_fx: Color = GameState.get_fx_style(p_kart)["color"]
			var p_name: String = GameState.CHARACTERS.get(p_char, { }).get("name", "LACHU")
			var show_pet: = SaveManager.is_kart_unlocked("frost_hound") and p_char != "shadow"
			kp.dot_color = Color(1.0, 0.82, 0.08) if p_char == "lachu" else Color(0.18, 0.62, 1.0)
			add_child(kp)
			kp.setup_kart(p_char, p_kart, p_name, true, track, track.snow_marks_parent, p_paint, p_wheels, p_fx, show_pet)
			player_kart = kp
		else:
			var rv: Dictionary = rivals[int(gs["r"])]
			kp.dot_color = rv["dot"]
			add_child(kp)
			kp.setup_kart(rv["char"], rv["kart"], rv["name"], false, track, track.snow_marks_parent)
		var spawn_pos: Vector3 = s["pos"] + s["right"] * float(gs["lat"]) + Vector3(0, 0.25, 0)
		kp.global_position = spawn_pos
		var fwd: Vector3 = s["tangent"]
		kp.heading_yaw = atan2(-fwd.x, -fwd.z)
		kp.rotation = Vector3(0, kp.heading_yaw, 0)
		racers.append(kp)
	mobile_controls = MobileControls.new()
	var pc: = PlayerController.new()
	add_child(pc)
	pc.setup(player_kart, mobile_controls)
	var ai_slot: = 0
	for r in racers:
		if not r.is_player:
			var ai: = AIRacer.new()
			add_child(ai)
			ai.setup(r, player_kart, GameState.selected_difficulty, ai_slot)
			ai_slot += 1
func _build_hud(t_def: Dictionary) -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var root: = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	mobile_controls.build_controls()
	mobile_controls.camera_toggled.connect(func():
		cam.toggle_mode()
		mobile_controls.refresh_control_mode_ui())
	mobile_controls.control_mode_toggled.connect(func():
		GameState.control_mode = 1 - GameState.control_mode
		SaveManager.save_game()
		mobile_controls.refresh_control_mode_ui())
	root.add_child(mobile_controls)
	var pos_box: = _make_navy_badge(Vector2(18, 14), Vector2(182, 82))
	root.add_child(pos_box)
	var pos_v: = VBoxContainer.new()
	pos_v.add_theme_constant_override("separation", -6)
	pos_box.add_child(pos_v)
	var p_hdr: = Label.new()
	p_hdr.text = "POS."
	p_hdr.add_theme_font_size_override("font_size", 18)
	p_hdr.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	pos_v.add_child(p_hdr)
	lbl_pos = Label.new()
	lbl_pos.text = "1/4"
	lbl_pos.add_theme_font_size_override("font_size", 46)
	lbl_pos.add_theme_color_override("font_color", Color(1.0, 0.84, 0.14))
	lbl_pos.add_theme_constant_override("outline_size", 6)
	lbl_pos.add_theme_color_override("font_outline_color", Color(0.04, 0.1, 0.24))
	pos_v.add_child(lbl_pos)
	var lap_box: = _make_navy_badge(Vector2(18, 102), Vector2(174, 46))
	root.add_child(lap_box)
	lbl_lap = Label.new()
	lbl_lap.text = "🏁 LAP 1/%d" % total_laps
	lbl_lap.add_theme_font_size_override("font_size", 22)
	lbl_lap.add_theme_color_override("font_color", Color.WHITE)
	lbl_lap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lap_box.add_child(lbl_lap)
	var btn_pause: = Button.new()
	btn_pause.text = "❚❚"
	btn_pause.focus_mode = Control.FOCUS_NONE
	btn_pause.anchor_left = 0.5 ; btn_pause.anchor_right = 0.5
	btn_pause.offset_left = -36 ; btn_pause.offset_right = 36
	btn_pause.offset_top = 14 ; btn_pause.offset_bottom = 86
	btn_pause.add_theme_font_size_override("font_size", 28)
	btn_pause.add_theme_color_override("font_color", Color.WHITE)
	var pst: = StyleBoxFlat.new()
	pst.bg_color = Color(0.08, 0.28, 0.68, 0.78)
	pst.border_color = Color(1, 1, 1, 0.9)
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(36)
	btn_pause.add_theme_stylebox_override("normal", pst)
	btn_pause.add_theme_stylebox_override("hover", pst)
	btn_pause.add_theme_stylebox_override("pressed", pst)
	btn_pause.pressed.connect(_toggle_pause)
	root.add_child(btn_pause)
	lbl_timer = Label.new()
	lbl_timer.text = "00:00.00"
	lbl_timer.anchor_left = 0.5 ; lbl_timer.anchor_right = 0.5
	lbl_timer.offset_left = -90 ; lbl_timer.offset_right = 90
	lbl_timer.offset_top = 90 ; lbl_timer.offset_bottom = 118
	lbl_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_timer.add_theme_font_size_override("font_size", 20)
	lbl_timer.add_theme_color_override("font_color", Color.WHITE)
	lbl_timer.add_theme_constant_override("outline_size", 4)
	lbl_timer.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.2))
	root.add_child(lbl_timer)
	lbl_mode_badge = Label.new()
	lbl_mode_badge.text = "%s • %s" % [t_def["name"].to_upper(), GameState.get_mode_name(GameState.selected_mode)]
	lbl_mode_badge.anchor_left = 0.5 ; lbl_mode_badge.anchor_right = 0.5
	lbl_mode_badge.offset_left = -220 ; lbl_mode_badge.offset_right = 220
	lbl_mode_badge.offset_top = 116 ; lbl_mode_badge.offset_bottom = 140
	lbl_mode_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_mode_badge.add_theme_font_size_override("font_size", 14)
	lbl_mode_badge.add_theme_color_override("font_color", Color(1.0, 0.9, 0.45))
	lbl_mode_badge.add_theme_constant_override("outline_size", 3)
	lbl_mode_badge.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.2))
	root.add_child(lbl_mode_badge)
	var tr_coin: = _make_currency_pill("res://assets/textures/coin_icon.png", "0")
	tr_coin["panel"].anchor_left = 1.0 ; tr_coin["panel"].anchor_right = 1.0
	tr_coin["panel"].offset_left = -194 ; tr_coin["panel"].offset_right = -18
	tr_coin["panel"].offset_top = 14 ; tr_coin["panel"].offset_bottom = 54
	lbl_coins = tr_coin["label"]
	root.add_child(tr_coin["panel"])
	var tr_cry: = _make_currency_pill("res://assets/textures/crystal_icon.png", "0")
	tr_cry["panel"].anchor_left = 1.0 ; tr_cry["panel"].anchor_right = 1.0
	tr_cry["panel"].offset_left = -194 ; tr_cry["panel"].offset_right = -18
	tr_cry["panel"].offset_top = 58 ; tr_cry["panel"].offset_bottom = 98
	lbl_crystals = tr_cry["label"]
	root.add_child(tr_cry["panel"])
	var spd_box: = _make_navy_badge(Vector2(0, 0), Vector2(168, 72))
	spd_box.anchor_left = 1.0 ; spd_box.anchor_right = 1.0
	spd_box.offset_left = -186 ; spd_box.offset_right = -18
	spd_box.offset_top = 104 ; spd_box.offset_bottom = 176
	var spd_v: = VBoxContainer.new()
	spd_v.add_theme_constant_override("separation", -8)
	spd_box.add_child(spd_v)
	var sk: = Label.new()
	sk.text = "KM/H"
	sk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sk.add_theme_font_size_override("font_size", 16)
	sk.add_theme_color_override("font_color", Color(0.84, 0.94, 1.0))
	spd_v.add_child(sk)
	lbl_speed = Label.new()
	lbl_speed.text = "0"
	lbl_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_speed.add_theme_font_size_override("font_size", 42)
	lbl_speed.add_theme_color_override("font_color", Color.WHITE)
	spd_v.add_child(lbl_speed)
	root.add_child(spd_box)
	minimap = MinimapRenderer.new()
	minimap.anchor_left = 1.0 ; minimap.anchor_right = 1.0
	minimap.offset_left = -186 ; minimap.offset_right = -18
	minimap.offset_top = 184 ; minimap.offset_bottom = 336
	minimap.setup(track.minimap_points, racers)
	root.add_child(minimap)
	lbl_countdown = Label.new()
	lbl_countdown.text = "3"
	lbl_countdown.anchor_left = 0.5 ; lbl_countdown.anchor_right = 0.5
	lbl_countdown.anchor_top = 0.24 ; lbl_countdown.anchor_bottom = 0.24
	lbl_countdown.offset_left = -220 ; lbl_countdown.offset_right = 220
	lbl_countdown.offset_top = -48 ; lbl_countdown.offset_bottom = 48
	lbl_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_countdown.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_countdown.add_theme_font_size_override("font_size", 82)
	lbl_countdown.add_theme_color_override("font_color", Color(1.0, 0.88, 0.16))
	lbl_countdown.add_theme_constant_override("outline_size", 10)
	lbl_countdown.add_theme_color_override("font_outline_color", Color(0.05, 0.14, 0.38))
	root.add_child(lbl_countdown)
	pause_panel = _build_pause_panel()
	pause_panel.visible = false
	root.add_child(pause_panel)
func _build_pause_panel() -> PanelContainer:
	var p: = PanelContainer.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.anchor_left = 0.5 ; p.anchor_right = 0.5
	p.anchor_top = 0.5 ; p.anchor_bottom = 0.5
	p.offset_left = -190 ; p.offset_right = 190
	p.offset_top = -198 ; p.offset_bottom = 198
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.14, 0.34, 0.94)
	st.border_color = Color(1.0, 0.82, 0.18)
	st.set_border_width_all(3)
	st.set_corner_radius_all(20)
	st.set_content_margin_all(24)
	p.add_theme_stylebox_override("panel", st)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var t: = Label.new()
	t.text = "PAUSED"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 36)
	t.add_theme_color_override("font_color", Color(1.0, 0.84, 0.18))
	v.add_child(t)
	var ctrl_row: = HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	var b_mode: = Button.new()
	b_mode.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_mode.text = "MODE: " + ("TOUCH" if GameState.control_mode == 1 else "TILT")
	b_mode.custom_minimum_size = Vector2(0, 40)
	b_mode.pressed.connect(func():
		GameState.control_mode = 1 - GameState.control_mode
		SaveManager.save_game()
		b_mode.text = "MODE: " + ("TOUCH" if GameState.control_mode == 1 else "TILT")
		if mobile_controls != null:
			mobile_controls.refresh_control_mode_ui())
	ctrl_row.add_child(b_mode)
	var b_inv: = Button.new()
	b_inv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_inv.text = "INVERT: " + ("ON" if GameState.tilt_invert else "OFF")
	b_inv.custom_minimum_size = Vector2(0, 40)
	b_inv.pressed.connect(func():
		GameState.tilt_invert = not GameState.tilt_invert
		SaveManager.save_game()
		b_inv.text = "INVERT: " + ("ON" if GameState.tilt_invert else "OFF"))
	ctrl_row.add_child(b_inv)
	var b_cal: = Button.new()
	b_cal.text = "CALIBRATE TILT NEUTRAL"
	b_cal.custom_minimum_size = Vector2(0, 38)
	b_cal.pressed.connect(func():
		var res: = PlayerController.calibrate_neutral_tilt()
		b_cal.text = "✓ CALIBRATED" if res["ok"] else "NO SENSOR")
	var btns: = [["RESUME", func(): _toggle_pause()], ["RESTART RACE", func():
			get_tree().paused = false
			GameState.start_race(GameState.selected_track_index, GameState.selected_mode, false)], ["TRACK SELECT", func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/TrackSelect.tscn")], ["MAIN MENU", func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")],]
	for bspec in btns:
		var b: = Button.new()
		b.text = bspec[0]
		b.custom_minimum_size = Vector2(0, 44)
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(bspec[1])
		v.add_child(b)
	v.add_child(ctrl_row)
	v.add_child(b_cal)
	return p
func _make_navy_badge(pos: Vector2, sz: Vector2) -> PanelContainer:
	var p: = PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = sz
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.2, 0.52, 0.82)
	st.border_color = Color(0.68, 0.88, 1.0, 0.72)
	st.set_border_width_all(2)
	st.set_corner_radius_all(14)
	st.skew = Vector2(-0.12, 0.0)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)
	return p
func _make_currency_pill(icon_path: String, initial: String) -> Dictionary:
	var p: = PanelContainer.new()
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.2, 0.52, 0.82)
	st.border_color = Color(0.84, 0.92, 1.0, 0.68)
	st.set_border_width_all(2)
	st.set_corner_radius_all(18)
	st.set_content_margin_all(4)
	p.add_theme_stylebox_override("panel", st)
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var icon: = TextureRect.new()
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	h.add_child(icon)
	var lbl: = Label.new()
	lbl.text = initial
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	h.add_child(lbl)
	return { "panel": p, "label": lbl }
func _toggle_pause() -> void:
	if race_finished:
		return
	var next_paused: = not get_tree().paused
	get_tree().paused = next_paused
	pause_panel.visible = next_paused
	if next_paused:
		AudioManager.update_engine(0.0, false)
		AudioManager.update_drift(false)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_toggle_pause()
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			_toggle_pause()
		elif event.keycode == KEY_C:
			cam.toggle_mode()
			if mobile_controls != null:
				mobile_controls.refresh_control_mode_ui()
		elif event.keycode == KEY_R and player_kart != null:
			player_kart.respawn_on_track()
func _process(delta: float) -> void:
	if track != null and player_kart != null:
		track.update_weather_follow(player_kart.global_position)
	if not race_started:
		countdown_timer -= delta
		var c_int: = int(ceil(countdown_timer))
		if c_int != last_count_int and c_int >= 1 and c_int <= 3:
			last_count_int = c_int
			lbl_countdown.text = str(c_int)
			AudioManager.play_sfx("countdown")
		if countdown_timer <= 0.0:
			race_started = true
			lbl_countdown.text = "GO!"
			AudioManager.play_sfx("go")
			for r in racers:
				r.controls_enabled = true
				r.current_lap_start = 0.0
			var tw: = create_tween()
			tw.tween_property(lbl_countdown, "modulate:a", 0.0, 0.85)
		return
	if not race_finished:
		race_elapsed += delta
		track.check_hazard_collisions(racers)
		_update_checkpoints_and_laps()
		if GameState.selected_mode == GameState.GameMode.SNOWSTORM_SURVIVAL:
			survival_timer -= delta
			lbl_timer.text = "⏱ %02d.%01d" % [int(max(0.0, survival_timer)), int(fmod(max(0.0, survival_timer), 1.0) * 10)]
			if survival_timer <= 0.0:
				_finish_player_race()
		else:
			lbl_timer.text = GameState.format_time(race_elapsed)
	var sorted: = _get_standings()
	var player_pos: = sorted.find(player_kart) + 1
	if player_pos <= 0:
		player_pos = 1
	lbl_pos.text = "%d/4" % player_pos
	lbl_lap.text = "🏁 LAP %d/%d" % [min(player_kart.lap, total_laps), total_laps]
	lbl_coins.text = str(player_kart.coins_collected)
	lbl_crystals.text = str(player_kart.crystals_collected)
	lbl_speed.text = str(player_kart.get_speed_kmh())
	mobile_controls.update_boost_meter(player_kart.get_boost_ratio())
func _update_checkpoints_and_laps() -> void:
	var n_pts: = track.get_point_count()
	var cp_count: = track.checkpoints.size()
	for r in racers:
		if r.finished:
			continue
		var frac: = float(r.spline_index) / float(n_pts)
		var cur_cp: = int(floor(frac * float(cp_count)))
		if r.next_checkpoint != 0 and cur_cp == r.next_checkpoint:
			r.next_checkpoint = (r.next_checkpoint + 1) % cp_count
		elif cur_cp == 0 and (r.next_checkpoint == 0 or r.next_checkpoint >= cp_count - 1):
			var lap_time: float = race_elapsed - r.current_lap_start
			if lap_time > 8.0 and lap_time < r.best_lap_time:
				r.best_lap_time = lap_time
			r.current_lap_start = race_elapsed
			r.next_checkpoint = 1
			if r.lap >= total_laps:
				r.finished = true
				r.finish_time = race_elapsed
				finish_order.append(r)
				if r.is_player:
					_finish_player_race()
			else:
				r.lap += 1
				if r.is_player:
					_show_flash_banner("LAP %d/%d!" % [r.lap, total_laps])
func _show_flash_banner(text: String) -> void:
	lbl_countdown.text = text
	lbl_countdown.modulate = Color(1, 1, 1, 1)
	var tw: = create_tween()
	tw.tween_interval(0.9)
	tw.tween_property(lbl_countdown, "modulate:a", 0.0, 0.5)
func _get_standings() -> Array:
	var arr: = racers.duplicate()
	arr.sort_custom(func(a: KartPhysics, b: KartPhysics) -> bool:
		if a.finished and b.finished:
			return a.finish_time < b.finish_time
		if a.finished != b.finished:
			return a.finished
		return a.race_progress > b.race_progress)
	return arr
func _finish_player_race() -> void:
	if race_finished:
		return
	race_finished = true
	cam.orbit_mode = true
	var standings: = _get_standings()
	var player_pos: = standings.find(player_kart) + 1
	var win_bonus: int = [150, 90, 50, 25][clampi(player_pos - 1, 0, 3)]
	var cry_bonus: int = [4, 2, 1, 0][clampi(player_pos - 1, 0, 3)]
	var total_coins: int = player_kart.coins_collected * 2 + win_bonus
	var total_crystals: int = player_kart.crystals_collected + cry_bonus
	if player_pos == 1:
		AudioManager.play_sfx("victory")
	else:
		AudioManager.play_sfx("defeat")
	var new_ach: = SaveManager.record_race_result(GameState.selected_track_index, player_pos, race_elapsed, player_kart.best_lap_time, total_coins, total_crystals, player_kart.drift_count, player_kart.jump_count, player_kart.distance_traveled)
	TelegramBridge.submit_score(GameState.selected_track_index, race_elapsed, total_coins, total_crystals)
	var standing_rows: Array = []
	for i in range(standings.size()):
		var sr: KartPhysics = standings[i]
		standing_rows.append({ "pos": i + 1, "name": sr.racer_name, "char_id": sr.char_id, "is_player": sr.is_player, "time": sr.finish_time if sr.finished else race_elapsed + (i * 1.4), "coins": sr.coins_collected, })
	GameState.last_race_results = { "track_index": GameState.selected_track_index, "track_name": TrackData.get_track(GameState.selected_track_index)["name"], "mode": GameState.get_mode_name(GameState.selected_mode), "position": player_pos, "race_time": race_elapsed, "best_lap": player_kart.best_lap_time, "coins_earned": total_coins, "crystals_earned": total_crystals, "coins_picked": player_kart.coins_collected, "crystals_picked": player_kart.crystals_collected, "drifts": player_kart.drift_count, "jumps": player_kart.jump_count, "new_achievements": new_ach, "standings": standing_rows, }
	lbl_countdown.text = "FINISH!" if player_pos <= 3 else "RACE OVER"
	lbl_countdown.modulate = Color(1.0, 0.88, 0.18, 1.0)
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://scenes/Results.tscn")
