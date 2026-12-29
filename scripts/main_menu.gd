extends Control
var _popup: PanelContainer
var _lbl_coins: Label
var _lbl_crystals: Label
var _lbl_stars: Label
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("menu")
	_build_ui()
func _style_btn(b: Button, bg_col: Color, border_col: Color = Color(1, 1, 1, 0.72), radius: int = 16) -> void:
	var st: = StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(radius)
	st.set_content_margin_all(10)
	var hv: = st.duplicate() ; hv.bg_color = bg_col.lightened(0.14)
	var pr: = st.duplicate() ; pr.bg_color = bg_col.darkened(0.15)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.focus_mode = Control.FOCUS_NONE
func _build_ui() -> void:
	var bg: = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/portraits/promo_key_art.jpg"):
		bg.texture = load("res://assets/portraits/promo_key_art.jpg")
	add_child(bg)
	var scrim: = ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.09, 0.24, 0.36)
	add_child(scrim)
	var top: = HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 26 ; top.offset_right = -26
	top.offset_top = 18 ; top.offset_bottom = 86
	top.add_theme_constant_override("separation", 14)
	add_child(top)
	var brand: = VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(brand)
	var sub: = Label.new()
	sub.text = "✦ THE LAST SUN EDITION ✦"
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(1.0, 0.9, 0.36))
	sub.add_theme_constant_override("outline_size", 5)
	sub.add_theme_color_override("font_outline_color", Color(0.04, 0.1, 0.28))
	brand.add_child(sub)
	_lbl_stars = _add_pill(top, "★", str(SaveManager.get_total_stars()) + "/30", Color(1.0, 0.82, 0.16))
	_lbl_coins = _add_pill_tex(top, "res://assets/textures/coin_icon.png", str(SaveManager.get_coins()))
	_lbl_crystals = _add_pill_tex(top, "res://assets/textures/crystal_icon.png", str(SaveManager.get_crystals()))
	var right_card: = PanelContainer.new()
	right_card.anchor_left = 1.0 ; right_card.anchor_right = 1.0
	right_card.anchor_top = 0.5 ; right_card.anchor_bottom = 0.5
	right_card.offset_left = -380 ; right_card.offset_right = -28
	right_card.offset_top = -188 ; right_card.offset_bottom = 176
	var cst: = StyleBoxFlat.new()
	cst.bg_color = Color(0.04, 0.12, 0.32, 0.84)
	cst.border_color = Color(1.0, 0.82, 0.22, 0.9)
	cst.set_border_width_all(3)
	cst.set_corner_radius_all(22)
	cst.set_content_margin_all(20)
	right_card.add_theme_stylebox_override("panel", cst)
	add_child(right_card)
	var rv: = VBoxContainer.new()
	rv.add_theme_constant_override("separation", 11)
	right_card.add_child(rv)
	var btn_play: = Button.new()
	btn_play.text = "▶  PLAY CHAMPIONSHIP"
	btn_play.custom_minimum_size = Vector2(0, 62)
	btn_play.add_theme_font_size_override("font_size", 24)
	_style_btn(btn_play, Color(0.95, 0.62, 0.04), Color(1.0, 0.94, 0.52), 18)
	btn_play.pressed.connect(func():
		GameState.selected_mode = GameState.GameMode.CHAMPIONSHIP
		get_tree().change_scene_to_file("res://scenes/TrackSelect.tscn"))
	rv.add_child(btn_play)
	var mode_row: = HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	rv.add_child(mode_row)
	var b_tt: = Button.new() ; b_tt.text = "TIME TRIAL" ; b_tt.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; b_tt.custom_minimum_size = Vector2(0, 44)
	_style_btn(b_tt, Color(0.08, 0.38, 0.86))
	b_tt.pressed.connect(func():
		GameState.selected_mode = GameState.GameMode.TIME_TRIAL
		get_tree().change_scene_to_file("res://scenes/TrackSelect.tscn"))
	mode_row.add_child(b_tt)
	var b_cr: = Button.new() ; b_cr.text = "COIN RUSH" ; b_cr.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; b_cr.custom_minimum_size = Vector2(0, 44)
	_style_btn(b_cr, Color(0.1, 0.54, 0.56))
	b_cr.pressed.connect(func():
		GameState.selected_mode = GameState.GameMode.COIN_RUSH
		get_tree().change_scene_to_file("res://scenes/TrackSelect.tscn"))
	mode_row.add_child(b_cr)
	var b_st: = Button.new() ; b_st.text = "❄  SNOWSTORM SURVIVAL" ; b_st.custom_minimum_size = Vector2(0, 46)
	b_st.add_theme_font_size_override("font_size", 17)
	_style_btn(b_st, Color(0.24, 0.32, 0.64))
	b_st.pressed.connect(func():
		GameState.selected_mode = GameState.GameMode.SNOWSTORM_SURVIVAL
		GameState.start_race(6, GameState.GameMode.SNOWSTORM_SURVIVAL, false))
	rv.add_child(b_st)
	var b_char: = Button.new() ; b_char.text = "HEROES: %s" % GameState.CHARACTERS[GameState.selected_character]["name"] ; b_char.custom_minimum_size = Vector2(0, 46)
	b_char.add_theme_font_size_override("font_size", 18)
	_style_btn(b_char, Color(0.1, 0.28, 0.62))
	b_char.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/CharacterSelect.tscn"))
	rv.add_child(b_char)
	var b_gar: = Button.new() ; b_gar.text = "KART GARAGE & UPGRADES" ; b_gar.custom_minimum_size = Vector2(0, 46)
	b_gar.add_theme_font_size_override("font_size", 18)
	_style_btn(b_gar, Color(0.46, 0.16, 0.72))
	b_gar.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Garage.tscn"))
	rv.add_child(b_gar)
	var bot: = HBoxContainer.new()
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_left = 26 ; bot.offset_right = -26
	bot.offset_top = -66 ; bot.offset_bottom = -16
	bot.add_theme_constant_override("separation", 10)
	add_child(bot)
	var utils: = [["STORY", func():
			GameState.pending_story_chapter = "prologue"
			GameState.return_scene_after_story = "res://scenes/MainMenu.tscn"
			get_tree().change_scene_to_file("res://scenes/StoryIntro.tscn")], ["CHALLENGES", func(): _open_challenges_popup()], ["TROPHIES", func(): _open_achievements_popup()], ["MULTIPLAYER", func(): _open_multiplayer_popup()], ["SETTINGS", func(): _open_settings_popup()],]
	for u in utils:
		var bu: = Button.new()
		bu.text = u[0]
		bu.custom_minimum_size = Vector2(126, 46)
		bu.add_theme_font_size_override("font_size", 15)
		_style_btn(bu, Color(0.06, 0.16, 0.38, 0.86), Color(0.62, 0.82, 1.0, 0.65), 14)
		bu.pressed.connect(u[1])
		bot.add_child(bu)
	var badge: = PanelContainer.new()
	badge.anchor_top = 1.0 ; badge.anchor_bottom = 1.0
	badge.offset_left = 26 ; badge.offset_right = 286
	badge.offset_top = -152 ; badge.offset_bottom = -78
	var bst: = StyleBoxFlat.new()
	bst.bg_color = Color(0.05, 0.14, 0.34, 0.86)
	bst.border_color = GameState.CHARACTERS[GameState.selected_character]["primary_color"]
	bst.set_border_width_all(3)
	bst.set_corner_radius_all(18)
	bst.set_content_margin_all(8)
	badge.add_theme_stylebox_override("panel", bst)
	add_child(badge)
	var bh: = HBoxContainer.new()
	bh.add_theme_constant_override("separation", 10)
	badge.add_child(bh)
	var p_img: = TextureRect.new()
	p_img.custom_minimum_size = Vector2(54, 54)
	p_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var ppath: String = GameState.CHARACTERS[GameState.selected_character]["portrait"]
	if ResourceLoader.exists(ppath):
		p_img.texture = load(ppath)
	bh.add_child(p_img)
	var bv: = VBoxContainer.new()
	bh.add_child(bv)
	var bn: = Label.new()
	bn.text = GameState.CHARACTERS[GameState.selected_character]["name"]
	bn.add_theme_font_size_override("font_size", 20)
	bn.add_theme_color_override("font_color", GameState.CHARACTERS[GameState.selected_character]["primary_color"])
	bv.add_child(bn)
	var bk: = Label.new()
	bk.text = GameState.KARTS.get(GameState.selected_kart, { }).get("name", "Sun Striker")
	bk.add_theme_font_size_override("font_size", 14)
	bk.add_theme_color_override("font_color", Color(0.86, 0.92, 1.0))
	bv.add_child(bk)
func _add_pill(parent: Node, glyph: String, val: String, col: Color) -> Label:
	var p: = PanelContainer.new()
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.04, 0.14, 0.34, 0.84)
	st.border_color = col
	st.set_border_width_all(2)
	st.set_corner_radius_all(20)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)
	var h: = HBoxContainer.new() ; h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	var g: = Label.new() ; g.text = glyph ; g.add_theme_font_size_override("font_size", 20) ; g.add_theme_color_override("font_color", col)
	h.add_child(g)
	var l: = Label.new() ; l.text = val ; l.add_theme_font_size_override("font_size", 20) ; l.add_theme_color_override("font_color", Color.WHITE)
	h.add_child(l)
	parent.add_child(p)
	return l
func _add_pill_tex(parent: Node, icon_path: String, val: String) -> Label:
	var p: = PanelContainer.new()
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.04, 0.14, 0.34, 0.84)
	st.border_color = Color(0.75, 0.9, 1.0, 0.72)
	st.set_border_width_all(2)
	st.set_corner_radius_all(20)
	st.set_content_margin_all(6)
	p.add_theme_stylebox_override("panel", st)
	var h: = HBoxContainer.new() ; h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var ic: = TextureRect.new()
	ic.custom_minimum_size = Vector2(28, 28)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(icon_path):
		ic.texture = load(icon_path)
	h.add_child(ic)
	var l: = Label.new() ; l.text = val ; l.add_theme_font_size_override("font_size", 20) ; l.add_theme_color_override("font_color", Color.WHITE)
	h.add_child(l)
	parent.add_child(p)
	return l
func _create_popup(title_txt: String) -> VBoxContainer:
	if _popup != null and is_instance_valid(_popup):
		_popup.queue_free()
	_popup = PanelContainer.new()
	_popup.anchor_left = 0.5 ; _popup.anchor_right = 0.5
	_popup.anchor_top = 0.5 ; _popup.anchor_bottom = 0.5
	_popup.offset_left = -310 ; _popup.offset_right = 310
	_popup.offset_top = -220 ; _popup.offset_bottom = 220
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.12, 0.3, 0.96)
	st.border_color = Color(1.0, 0.82, 0.22)
	st.set_border_width_all(3)
	st.set_corner_radius_all(20)
	st.set_content_margin_all(20)
	_popup.add_theme_stylebox_override("panel", st)
	add_child(_popup)
	var v: = VBoxContainer.new() ; v.add_theme_constant_override("separation", 10)
	_popup.add_child(v)
	var hdr: = HBoxContainer.new() ; v.add_child(hdr)
	var t: = Label.new() ; t.text = title_txt ; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_font_size_override("font_size", 26) ; t.add_theme_color_override("font_color", Color(1.0, 0.84, 0.18))
	hdr.add_child(t)
	var cx: = Button.new() ; cx.text = "✕" ; cx.custom_minimum_size = Vector2(40, 36)
	cx.pressed.connect(func(): _popup.queue_free())
	hdr.add_child(cx)
	return v
func _refresh_currencies() -> void:
	_lbl_coins.text = str(SaveManager.get_coins())
	_lbl_crystals.text = str(SaveManager.get_crystals())
	_lbl_stars.text = str(SaveManager.get_total_stars()) + "/30"
func _open_challenges_popup() -> void:
	var v: = _create_popup("DAILY CHALLENGES")
	for ch in SaveManager.get_daily_challenges():
		var h: = HBoxContainer.new() ; h.add_theme_constant_override("separation", 10) ; v.add_child(h)
		var l: = Label.new()
		l.text = "%s (%d/%d)\nReward: +%d Coins, +%d Crystal" % [ch["title"], ch["progress"], ch["goal"], ch["reward_coins"], ch["reward_crystals"]]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_theme_font_size_override("font_size", 16)
		h.add_child(l)
		var b: = Button.new()
		b.custom_minimum_size = Vector2(110, 44)
		if ch["claimed"]:
			b.text = "CLAIMED" ; b.disabled = true
		elif int(ch["progress"]) >= int(ch["goal"]):
			b.text = "CLAIM"
			b.pressed.connect(func():
				SaveManager.claim_daily(ch["id"])
				_refresh_currencies()
				_open_challenges_popup())
		else:
			b.text = "IN PROGRESS" ; b.disabled = true
		h.add_child(b)
	var st_data: Dictionary = SaveManager.data.get("stats", { })
	var sl: = Label.new()
	sl.text = "\nSTATS — Races: %d  |  Wins: %d  |  Drifts: %d  |  Distance: %.1f km" % [int(st_data.get("races_completed", 0)), int(st_data.get("races_won", 0)), int(st_data.get("total_drifts", 0)), float(st_data.get("total_distance_m", 0.0)) / 1000.0,]
	sl.add_theme_font_size_override("font_size", 14)
	sl.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	v.add_child(sl)
func _open_achievements_popup() -> void:
	var v: = _create_popup("ACHIEVEMENTS")
	var unlocked: Array = SaveManager.data.get("achievements", [])
	for ach in GameState.ACHIEVEMENTS:
		var got: bool = ach["id"] in unlocked
		var l: = Label.new()
		l.text = ("%s  %s — %s" % ["🏆" if got else "🔒", ach["title"], ach["desc"]])
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36) if got else Color(0.68, 0.74, 0.84))
		v.add_child(l)
func _open_multiplayer_popup() -> void:
	var v: = _create_popup("ONLINE & TELEGRAM READY")
	var l1: = Label.new()
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l1.text = "Multiplayer Architecture:\n" + NetworkManager.get_status_text() + "\n\nThis build intentionally does NOT fake online multiplayer with local AI. Attach a live WebSocket/ENet signaling backend to NetworkManager to enable online races."
	l1.add_theme_font_size_override("font_size", 15)
	v.add_child(l1)
	var l2: = Label.new()
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.text = "\nTelegram Mini App Bridge:\nEnvironment: %s\nPlayer ID: %s\n(HTML5 export is ready; test inside Telegram before claiming live compatibility.)" % ["Telegram WebApp Detected" if TelegramBridge.is_telegram_active() else "Standalone / Local", TelegramBridge.get_player_identity()["id"]]
	l2.add_theme_font_size_override("font_size", 15)
	l2.add_theme_color_override("font_color", Color(0.64, 0.9, 1.0))
	v.add_child(l2)
func _open_settings_popup() -> void:
	var v: = _create_popup("SETTINGS — CONTROLS & GRAPHICS")
	_popup.offset_top = -255 ; _popup.offset_bottom = 255
	var scroll: = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)
	var sv: = VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 8)
	scroll.add_child(sv)
	var cm_lbl: = Label.new() ; cm_lbl.text = "Steering Mode (Auto-Acceleration is ALWAYS ON):"
	cm_lbl.add_theme_font_size_override("font_size", 14)
	sv.add_child(cm_lbl)
	var cm_row: = HBoxContainer.new() ; cm_row.add_theme_constant_override("separation", 8) ; sv.add_child(cm_row)
	for pair in [[0, "TILT (GYRO/ACCEL)"], [1, "TOUCH BUTTONS"]]:
		var b: = Button.new() ; b.text = pair[1] ; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; b.custom_minimum_size = Vector2(0, 40)
		if GameState.control_mode == int(pair[0]):
			_style_btn(b, Color(0.14, 0.56, 0.96))
		b.pressed.connect(func():
			GameState.control_mode = int(pair[0])
			SaveManager.save_game()
			_open_settings_popup())
		cm_row.add_child(b)
	var sens_l: = Label.new() ; sens_l.text = "Tilt Sensitivity: %.2fx" % GameState.tilt_sensitivity
	sv.add_child(sens_l)
	var sens_s: = HSlider.new() ; sens_s.min_value = 0.5 ; sens_s.max_value = 2.5 ; sens_s.step = 0.05 ; sens_s.value = GameState.tilt_sensitivity
	sens_s.value_changed.connect(func(val):
		GameState.tilt_sensitivity = float(val)
		sens_l.text = "Tilt Sensitivity: %.2fx" % GameState.tilt_sensitivity
		SaveManager.save_game())
	sv.add_child(sens_s)
	var dz_l: = Label.new() ; dz_l.text = "Tilt Dead Zone: %.2f" % GameState.tilt_dead_zone
	sv.add_child(dz_l)
	var dz_s: = HSlider.new() ; dz_s.min_value = 0.02 ; dz_s.max_value = 0.22 ; dz_s.step = 0.01 ; dz_s.value = GameState.tilt_dead_zone
	dz_s.value_changed.connect(func(val):
		GameState.tilt_dead_zone = float(val)
		dz_l.text = "Tilt Dead Zone: %.2f" % GameState.tilt_dead_zone
		SaveManager.save_game())
	sv.add_child(dz_s)
	var spd_l: = Label.new() ; spd_l.text = "Max Speed Limit: %d KM/H" % GameState.speed_cap_kmh
	sv.add_child(spd_l)
	var spd_s: = HSlider.new() ; spd_s.min_value = 100 ; spd_s.max_value = 180 ; spd_s.step = 5 ; spd_s.value = GameState.speed_cap_kmh
	spd_s.value_changed.connect(func(val):
		GameState.speed_cap_kmh = int(val)
		spd_l.text = "Max Speed Limit: %d KM/H" % GameState.speed_cap_kmh
		SaveManager.save_game())
	sv.add_child(spd_s)
	var cal_row: = HBoxContainer.new() ; cal_row.add_theme_constant_override("separation", 10) ; sv.add_child(cal_row)
	var cal_msg: = Label.new()
	cal_msg.text = "Sensor: " + ("Active (offset %+.2f)" % GameState.tilt_calibration_offset if PlayerController.has_motion_sensor() else "No sensor detected (fallback ready)")
	cal_msg.add_theme_font_size_override("font_size", 12)
	cal_msg.add_theme_color_override("font_color", Color(0.68, 0.9, 1.0))
	var cal_btn: = Button.new() ; cal_btn.text = "CALIBRATE TILT NEUTRAL" ; cal_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; cal_btn.custom_minimum_size = Vector2(0, 38)
	_style_btn(cal_btn, Color(0.1, 0.56, 0.48))
	cal_btn.pressed.connect(func():
		var res: = PlayerController.calibrate_neutral_tilt()
		cal_msg.text = str(res["message"]))
	cal_row.add_child(cal_btn)
	var inv_chk: = CheckButton.new()
	inv_chk.text = "Invert Tilt"
	inv_chk.button_pressed = GameState.tilt_invert
	inv_chk.toggled.connect(func(on):
		GameState.tilt_invert = on
		SaveManager.save_game())
	cal_row.add_child(inv_chk)
	sv.add_child(cal_msg)
	var ql: = Label.new() ; ql.text = "Graphics Quality (Android FPS Optimization):"
	sv.add_child(ql)
	var qrow: = HBoxContainer.new() ; qrow.add_theme_constant_override("separation", 8) ; sv.add_child(qrow)
	var names: = ["LOW", "MEDIUM", "HIGH"]
	for i in range(3):
		var b: = Button.new() ; b.text = names[i] ; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; b.custom_minimum_size = Vector2(0, 38)
		if GameState.graphics_quality == i:
			_style_btn(b, Color(0.14, 0.56, 0.96))
		b.pressed.connect(func():
			GameState.graphics_quality = i
			SaveManager.save_game()
			_open_settings_popup())
		qrow.add_child(b)
	var m_chk: = CheckButton.new()
	m_chk.text = "Mute Audio"
	m_chk.button_pressed = AudioManager.muted
	m_chk.toggled.connect(func(on): AudioManager.set_volumes(AudioManager.sfx_volume, AudioManager.music_volume, on))
	sv.add_child(m_chk)
	var reset_b: = Button.new() ; reset_b.text = "RESET SAVE DATA" ; reset_b.custom_minimum_size = Vector2(0, 38)
	_style_btn(reset_b, Color(0.72, 0.16, 0.18))
	reset_b.pressed.connect(func():
		SaveManager.reset_progress()
		_refresh_currencies()
		_open_settings_popup())
	sv.add_child(reset_b)
