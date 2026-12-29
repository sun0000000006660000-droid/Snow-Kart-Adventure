extends Node3D
var _turntable: Node3D
var _active_char: String = "lachu"
var _lbl_name: Label
var _lbl_title: Label
var _lbl_quote: Label
var _portrait_rect: TextureRect
var _btn_select: Button
var _stat_bars: Dictionary = { }
func _ready() -> void:
	_active_char = GameState.selected_character
	_build_3d_stage()
	_build_ui()
	_show_character(_active_char)
func _build_3d_stage() -> void:
	var we: = WorldEnvironment.new()
	var env: = Environment.new()
	var sky: = Sky.new()
	var psky: = ProceduralSkyMaterial.new()
	psky.sky_top_color = Color(0.06, 0.22, 0.56)
	psky.sky_horizon_color = Color(0.46, 0.72, 0.96)
	psky.ground_horizon_color = Color(0.28, 0.5, 0.8)
	psky.ground_bottom_color = Color(0.06, 0.14, 0.32)
	sky.sky_material = psky
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.8, 0.98)
	env.ambient_light_energy = 0.75
	we.environment = env
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32, 34, 0)
	sun.light_energy = 1.25
	add_child(sun)
	var floor_mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 4.2 ; cm.bottom_radius = 4.6 ; cm.height = 0.35 ; cm.radial_segments = 32
	floor_mi.mesh = cm
	floor_mi.position = Vector3(-1.4, -0.18, 0)
	floor_mi.material_override = ModelBuilder.make_std_mat(Color(0.1, 0.24, 0.52), 0.28, 0.55)
	add_child(floor_mi)
	var cam: = Camera3D.new()
	cam.position = Vector3(-1.4, 2.05, 5.2)
	cam.fov = 48.0
	add_child(cam)
	cam.look_at(Vector3(-0.9, 0.88, 0.0), Vector3.UP)
	_turntable = Node3D.new()
	_turntable.position = Vector3(-1.4, 0.0, 0)
	_turntable.rotation_degrees = Vector3(0, 152, 0)
	add_child(_turntable)
func _build_ui() -> void:
	var cl: = CanvasLayer.new()
	add_child(cl)
	var root: = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(root)
	var hdr: = HBoxContainer.new()
	hdr.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hdr.offset_left = 24 ; hdr.offset_right = -24 ; hdr.offset_top = 16 ; hdr.offset_bottom = 72
	root.add_child(hdr)
	var back: = Button.new() ; back.text = "← BACK" ; back.custom_minimum_size = Vector2(120, 48)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	hdr.add_child(back)
	var ttl: = Label.new() ; ttl.text = "  CHOOSE YOUR HERO" ; ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 32) ; ttl.add_theme_color_override("font_color", Color.WHITE)
	ttl.add_theme_constant_override("outline_size", 6) ; ttl.add_theme_color_override("font_outline_color", Color(0.04, 0.12, 0.3))
	hdr.add_child(ttl)
	var panel: = PanelContainer.new()
	panel.anchor_left = 1.0 ; panel.anchor_right = 1.0
	panel.anchor_top = 0.5 ; panel.anchor_bottom = 0.5
	panel.offset_left = -430 ; panel.offset_right = -28
	panel.offset_top = -248 ; panel.offset_bottom = 228
	var pst: = StyleBoxFlat.new()
	pst.bg_color = Color(0.04, 0.12, 0.3, 0.9)
	pst.border_color = Color(1.0, 0.82, 0.18)
	pst.set_border_width_all(3) ; pst.set_corner_radius_all(20) ; pst.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)
	var pv: = VBoxContainer.new() ; pv.add_theme_constant_override("separation", 10)
	panel.add_child(pv)
	var top_h: = HBoxContainer.new() ; top_h.add_theme_constant_override("separation", 14)
	pv.add_child(top_h)
	_portrait_rect = TextureRect.new()
	_portrait_rect.custom_minimum_size = Vector2(110, 110)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	top_h.add_child(_portrait_rect)
	var tv: = VBoxContainer.new() ; top_h.add_child(tv)
	_lbl_name = Label.new() ; _lbl_name.add_theme_font_size_override("font_size", 32)
	tv.add_child(_lbl_name)
	_lbl_title = Label.new() ; _lbl_title.add_theme_font_size_override("font_size", 18) ; _lbl_title.add_theme_color_override("font_color", Color(0.84, 0.92, 1.0))
	tv.add_child(_lbl_title)
	_lbl_quote = Label.new() ; _lbl_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART ; _lbl_quote.custom_minimum_size = Vector2(240, 0)
	_lbl_quote.add_theme_font_size_override("font_size", 14) ; _lbl_quote.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	tv.add_child(_lbl_quote)
	for s_key in [["speed", "TOP SPEED"], ["accel", "ACCELERATION"], ["handling", "HANDLING"], ["boost", "NITRO BOOST"]]:
		var sh: = HBoxContainer.new() ; pv.add_child(sh)
		var sl: = Label.new() ; sl.text = s_key[1] ; sl.custom_minimum_size = Vector2(130, 0) ; sl.add_theme_font_size_override("font_size", 15)
		sh.add_child(sl)
		var bar: = ProgressBar.new() ; bar.min_value = 0 ; bar.max_value = 100 ; bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; bar.custom_minimum_size = Vector2(0, 18)
		sh.add_child(bar)
		_stat_bars[s_key[0]] = bar
	_btn_select = Button.new()
	_btn_select.custom_minimum_size = Vector2(0, 56)
	_btn_select.add_theme_font_size_override("font_size", 22)
	_btn_select.pressed.connect(_on_select_pressed)
	pv.add_child(_btn_select)
	var race_now: = Button.new()
	race_now.text = "GO TO TRACKS →"
	race_now.custom_minimum_size = Vector2(0, 44)
	race_now.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/TrackSelect.tscn"))
	pv.add_child(race_now)
	var tabs: = HBoxContainer.new()
	tabs.anchor_left = 0.0 ; tabs.anchor_right = 0.0
	tabs.anchor_top = 1.0 ; tabs.anchor_bottom = 1.0
	tabs.offset_left = 28 ; tabs.offset_right = 620
	tabs.offset_top = -88 ; tabs.offset_bottom = -20
	tabs.add_theme_constant_override("separation", 12)
	root.add_child(tabs)
	for cid in ["lachu", "ava", "shadow"]:
		var cd: Dictionary = GameState.CHARACTERS[cid]
		var b: = Button.new()
		b.text = cd["name"]
		b.custom_minimum_size = Vector2(170, 56)
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(func(): _show_character(cid))
		tabs.add_child(b)
func _show_character(cid: String) -> void:
	_active_char = cid
	var cd: Dictionary = GameState.CHARACTERS[cid]
	_lbl_name.text = cd["name"]
	_lbl_name.add_theme_color_override("font_color", cd["primary_color"])
	_lbl_title.text = cd["title"]
	_lbl_quote.text = "\"%s\"" % cd["tagline"]
	if ResourceLoader.exists(cd["portrait"]):
		_portrait_rect.texture = load(cd["portrait"])
	for k in _stat_bars.keys():
		_stat_bars[k].value = float(cd["stats"][k])
	for ch in _turntable.get_children():
		ch.queue_free()
	var kart_id: String = cd["default_kart"]
	var res: = ModelBuilder.build_kart(cid, kart_id)
	_turntable.add_child(res["root"])
	var unlocked: = (cid != "shadow") or SaveManager.is_kart_unlocked("frost_hound")
	if unlocked:
		_btn_select.text = "SELECTED ✓" if GameState.selected_character == cid else "SELECT %s" % cd["name"]
	else:
		_btn_select.text = "UNLOCK (%d 💎)" % int(cd.get("unlock_crystals", 15))
func _on_select_pressed() -> void:
	var cd: Dictionary = GameState.CHARACTERS[_active_char]
	var unlocked: = (_active_char != "shadow") or SaveManager.is_kart_unlocked("frost_hound")
	if not unlocked:
		var cost: = int(cd.get("unlock_crystals", 15))
		if SaveManager.spend_currency(0, cost):
			SaveManager.unlock_kart("frost_hound")
		else:
			_btn_select.text = "NEED %d CRYSTALS" % cost
			return
	GameState.selected_character = _active_char
	GameState.selected_kart = cd["default_kart"]
	SaveManager.save_game()
	_show_character(_active_char)
func _process(delta: float) -> void:
	if _turntable != null:
		_turntable.rotation.y += delta * 0.55
