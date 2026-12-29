extends Node3D
var _turntable: Node3D
var _active_kart: String = "sun_striker"
var _lbl_coins: Label
var _lbl_crystals: Label
var _lbl_name: Label
var _lbl_desc: Label
var _btn_equip: Button
var _upgrades_box: VBoxContainer
var _custom_box: VBoxContainer
func _ready() -> void:
	_active_kart = GameState.selected_kart
	_build_3d_stage()
	_build_ui()
	_refresh_garage()
func _build_3d_stage() -> void:
	var we: = WorldEnvironment.new()
	var env: = Environment.new()
	var sky: = Sky.new()
	var psky: = ProceduralSkyMaterial.new()
	psky.sky_top_color = Color(0.05, 0.16, 0.42)
	psky.sky_horizon_color = Color(0.28, 0.54, 0.86)
	psky.ground_horizon_color = Color(0.16, 0.34, 0.62)
	psky.ground_bottom_color = Color(0.04, 0.09, 0.22)
	sky.sky_material = psky
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.78, 0.98)
	env.ambient_light_energy = 0.78
	we.environment = env
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-36, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)
	var pad: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 4.2 ; cm.bottom_radius = 4.6 ; cm.height = 0.36 ; cm.radial_segments = 32
	pad.mesh = cm
	pad.position = Vector3(-1.5, -0.18, 0)
	pad.material_override = ModelBuilder.make_std_mat(Color(0.12, 0.22, 0.44), 0.26, 0.6)
	add_child(pad)
	var cam: = Camera3D.new()
	cam.position = Vector3(-1.5, 2.2, 5.4)
	cam.fov = 48.0
	add_child(cam)
	cam.look_at(Vector3(-0.7, 0.85, 0), Vector3.UP)
	_turntable = Node3D.new()
	_turntable.position = Vector3(-1.5, 0, 0)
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
	hdr.offset_left = 22 ; hdr.offset_right = -22 ; hdr.offset_top = 14 ; hdr.offset_bottom = 66
	hdr.add_theme_constant_override("separation", 14)
	root.add_child(hdr)
	var back: = Button.new() ; back.text = "← BACK" ; back.custom_minimum_size = Vector2(115, 44)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	hdr.add_child(back)
	var ttl: = Label.new() ; ttl.text = "KART GARAGE & UPGRADES" ; ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 28) ; ttl.add_theme_color_override("font_color", Color.WHITE)
	hdr.add_child(ttl)
	_lbl_coins = Label.new() ; _lbl_coins.add_theme_font_size_override("font_size", 22) ; _lbl_coins.add_theme_color_override("font_color", Color(1, 0.84, 0.16))
	hdr.add_child(_lbl_coins)
	_lbl_crystals = Label.new() ; _lbl_crystals.add_theme_font_size_override("font_size", 22) ; _lbl_crystals.add_theme_color_override("font_color", Color(0.88, 0.45, 1.0))
	hdr.add_child(_lbl_crystals)
	var panel: = PanelContainer.new()
	panel.anchor_left = 1.0 ; panel.anchor_right = 1.0
	panel.offset_left = -465 ; panel.offset_right = -20
	panel.offset_top = 74 ; panel.offset_bottom = 626
	var pst: = StyleBoxFlat.new()
	pst.bg_color = Color(0.04, 0.11, 0.28, 0.92)
	pst.border_color = Color(0.62, 0.86, 1.0, 0.72)
	pst.set_border_width_all(2) ; pst.set_corner_radius_all(18) ; pst.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)
	var scroll: = ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(scroll)
	var pv: = VBoxContainer.new() ; pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; pv.add_theme_constant_override("separation", 8)
	scroll.add_child(pv)
	_lbl_name = Label.new() ; _lbl_name.add_theme_font_size_override("font_size", 26) ; _lbl_name.add_theme_color_override("font_color", Color(1.0, 0.84, 0.18))
	pv.add_child(_lbl_name)
	_lbl_desc = Label.new() ; _lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART ; _lbl_desc.add_theme_font_size_override("font_size", 13)
	pv.add_child(_lbl_desc)
	_btn_equip = Button.new() ; _btn_equip.custom_minimum_size = Vector2(0, 44) ; _btn_equip.add_theme_font_size_override("font_size", 18)
	_btn_equip.pressed.connect(_on_equip_pressed)
	pv.add_child(_btn_equip)
	var uh: = Label.new() ; uh.text = "PERFORMANCE UPGRADES (LVL 1–5)" ; uh.add_theme_font_size_override("font_size", 15) ; uh.add_theme_color_override("font_color", Color(0.42, 0.86, 1.0))
	pv.add_child(uh)
	_upgrades_box = VBoxContainer.new() ; _upgrades_box.add_theme_constant_override("separation", 6)
	pv.add_child(_upgrades_box)
	var ch: = Label.new() ; ch.text = "PAINT • WHEELS • FX TRAIL" ; ch.add_theme_font_size_override("font_size", 15) ; ch.add_theme_color_override("font_color", Color(0.88, 0.56, 1.0))
	pv.add_child(ch)
	_custom_box = VBoxContainer.new() ; _custom_box.add_theme_constant_override("separation", 6)
	pv.add_child(_custom_box)
	var bar: = HBoxContainer.new()
	bar.anchor_top = 1.0 ; bar.anchor_bottom = 1.0
	bar.offset_left = 20 ; bar.offset_right = 780 ; bar.offset_top = -74 ; bar.offset_bottom = -18
	bar.add_theme_constant_override("separation", 8)
	root.add_child(bar)
	for kid in ["sun_striker", "moon_glide", "frost_viper", "aurora_spark", "frost_hound", "solar_apex"]:
		var b: = Button.new()
		b.text = GameState.KARTS[kid]["name"]
		b.custom_minimum_size = Vector2(118, 48)
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func():
			_active_kart = kid
			_refresh_garage())
		bar.add_child(b)
func _refresh_garage() -> void:
	_lbl_coins.text = "🪙 %d" % SaveManager.get_coins()
	_lbl_crystals.text = "  💎 %d" % SaveManager.get_crystals()
	var kd: Dictionary = GameState.KARTS[_active_kart]
	_lbl_name.text = kd["name"].to_upper()
	_lbl_desc.text = kd["description"]
	var unlocked: = SaveManager.is_kart_unlocked(_active_kart)
	if unlocked:
		_btn_equip.text = "EQUIPPED ✓" if GameState.selected_kart == _active_kart else "EQUIP KART"
	else:
		var cost_txt: = ""
		if int(kd["cost_coins"]) > 0:
			cost_txt += "%d Coins " % int(kd["cost_coins"])
		if int(kd["cost_crystals"]) > 0:
			cost_txt += "%d Crystals" % int(kd["cost_crystals"])
		_btn_equip.text = "UNLOCK (%s)" % cost_txt.strip_edges()
	for ch in _turntable.get_children():
		ch.queue_free()
	var paint_col: = GameState.get_kart_paint_color(_active_kart)
	var wheels: = GameState.get_wheel_style(_active_kart)
	var driver_id: = "shadow" if _active_kart == "frost_hound" else GameState.selected_character
	var built: = ModelBuilder.build_kart(driver_id, _active_kart, paint_col, wheels)
	_turntable.add_child(built["root"])
	for ch in _upgrades_box.get_children():
		ch.queue_free()
	var up: = SaveManager.get_kart_upgrades(_active_kart)
	for spec in [["engine", "Engine"], ["accel", "Acceleration"], ["handling", "Handling"], ["braking", "Braking"], ["boost", "Boost Cap"]]:
		var sk: String = spec[0]
		var lvl: = int(up.get(sk, 1))
		var row: = HBoxContainer.new() ; row.add_theme_constant_override("separation", 8)
		var l: = Label.new() ; l.text = "%s Lv.%d/5" % [spec[1], lvl] ; l.custom_minimum_size = Vector2(140, 0) ; l.add_theme_font_size_override("font_size", 14)
		row.add_child(l)
		var bar: = ProgressBar.new() ; bar.min_value = 0 ; bar.max_value = 5 ; bar.value = lvl ; bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; bar.custom_minimum_size = Vector2(0, 16)
		row.add_child(bar)
		var ub: = Button.new() ; ub.custom_minimum_size = Vector2(96, 32) ; ub.add_theme_font_size_override("font_size", 13)
		if lvl >= 5:
			ub.text = "MAX" ; ub.disabled = true
		else:
			ub.text = "↑ %d 🪙" % SaveManager.get_upgrade_cost(lvl)
			ub.disabled = not unlocked
			ub.pressed.connect(func():
				if SaveManager.upgrade_kart_stat(_active_kart, sk):
					_refresh_garage())
		row.add_child(ub)
		_upgrades_box.add_child(row)
	for ch in _custom_box.get_children():
		ch.queue_free()
	var cur_custom: = SaveManager.get_kart_customization(_active_kart)
	_add_custom_row("Paint:", GameState.PAINTS, "unlocked_paints", "paint", cur_custom["paint"], unlocked)
	_add_custom_row("Wheels:", GameState.WHEEL_STYLES, "unlocked_wheels", "wheels", cur_custom["wheels"], unlocked)
	_add_custom_row("FX:", GameState.FX_STYLES, "unlocked_fx", "fx", cur_custom["fx"], unlocked)
func _add_custom_row(label_txt: String, items: Array, bucket: String, slot: String, active_id: String, kart_unlocked: bool) -> void:
	var row_hdr: = Label.new() ; row_hdr.text = label_txt ; row_hdr.add_theme_font_size_override("font_size", 13)
	_custom_box.add_child(row_hdr)
	var flow: = HFlowContainer.new()
	_custom_box.add_child(flow)
	for item in items:
		var id: String = item["id"]
		var owned: = SaveManager.is_item_unlocked(bucket, id)
		var b: = Button.new()
		b.add_theme_font_size_override("font_size", 12)
		if owned:
			b.text = ("✓ " if active_id == id else "") + item["name"]
		else:
			var cost_s: = ("%d🪙" % int(item["cost_coins"])) if int(item["cost_coins"]) > 0 else("%d💎" % int(item["cost_crystals"]))
			b.text = "%s (%s)" % [item["name"], cost_s]
		b.disabled = not kart_unlocked
		b.pressed.connect(func():
			if not owned:
				if not SaveManager.spend_currency(int(item["cost_coins"]), int(item["cost_crystals"])):
					return
				SaveManager.unlock_item(bucket, id)
			SaveManager.set_kart_customization(_active_kart, slot, id)
			_refresh_garage())
		flow.add_child(b)
func _on_equip_pressed() -> void:
	var kd: Dictionary = GameState.KARTS[_active_kart]
	if not SaveManager.is_kart_unlocked(_active_kart):
		if not SaveManager.spend_currency(int(kd["cost_coins"]), int(kd["cost_crystals"])):
			return
		SaveManager.unlock_kart(_active_kart)
	GameState.selected_kart = _active_kart
	SaveManager.save_game()
	_refresh_garage()
func _process(delta: float) -> void:
	if _turntable != null:
		_turntable.rotation.y += delta * 0.45
