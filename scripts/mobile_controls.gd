class_name MobileControls
extends Control
var left_pressed: bool = false
var right_pressed: bool = false
var brake_pressed: bool = false
var drift_pressed: bool = false
var boost_pressed: bool = false
signal camera_toggled()
signal control_mode_toggled()
var _btn_left: Button
var _btn_right: Button
var _boost_bar: ProgressBar
var _btn_boost: Button
var _btn_cam: Button
var _btn_mode: Button
var _tilt_panel: Control
var _tilt_needle: ColorRect
var _tilt_status: Label
var _holds: Array = []
var _touches: Dictionary = { }
var _uses_touch: bool = false
func build_controls() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holds.clear()
	if not SaveManager.data["settings"].has("controls_v2"):
		SaveManager.data["settings"]["controls_v2"] = true
		GameState.control_mode = 1
		SaveManager.save_game()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{window.Telegram.WebApp.disableVerticalSwipes()}catch(e){}", true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_btn_left = _make_circle_btn("‹", Vector2(150, 150), 72)
	_btn_left.anchor_left = 0.0 ; _btn_left.anchor_right = 0.0
	_btn_left.anchor_top = 1.0 ; _btn_left.anchor_bottom = 1.0
	_btn_left.offset_left = 30 ; _btn_left.offset_right = 180
	_btn_left.offset_top = -194 ; _btn_left.offset_bottom = -44
	_bind_hold(_btn_left, func(v): left_pressed = v)
	add_child(_btn_left)
	_btn_right = _make_circle_btn("›", Vector2(150, 150), 72)
	_btn_right.anchor_left = 1.0 ; _btn_right.anchor_right = 1.0
	_btn_right.anchor_top = 1.0 ; _btn_right.anchor_bottom = 1.0
	_btn_right.offset_left = -180 ; _btn_right.offset_right = -30
	_btn_right.offset_top = -194 ; _btn_right.offset_bottom = -44
	_bind_hold(_btn_right, func(v): right_pressed = v)
	add_child(_btn_right)
	_tilt_panel = Control.new()
	_tilt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tilt_panel.anchor_left = 0.5 ; _tilt_panel.anchor_right = 0.5
	_tilt_panel.anchor_top = 1.0 ; _tilt_panel.anchor_bottom = 1.0
	_tilt_panel.offset_left = -132 ; _tilt_panel.offset_right = 132
	_tilt_panel.offset_top = -64 ; _tilt_panel.offset_bottom = -2
	add_child(_tilt_panel)
	var track_bg: = Panel.new()
	track_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_bg.position = Vector2(0, 20)
	track_bg.size = Vector2(264, 18)
	var tbst: = StyleBoxFlat.new()
	tbst.bg_color = Color(0.05, 0.14, 0.34, 0.58)
	tbst.border_color = Color(0.68, 0.9, 1.0, 0.72)
	tbst.set_border_width_all(2)
	tbst.set_corner_radius_all(9)
	track_bg.add_theme_stylebox_override("panel", tbst)
	_tilt_panel.add_child(track_bg)
	var tick: = ColorRect.new()
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tick.color = Color(1, 1, 1, 0.65)
	tick.position = Vector2(131, 16)
	tick.size = Vector2(2, 26)
	_tilt_panel.add_child(tick)
	_tilt_needle = ColorRect.new()
	_tilt_needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tilt_needle.color = Color(0.28, 0.92, 1.0, 0.95)
	_tilt_needle.position = Vector2(122, 18)
	_tilt_needle.size = Vector2(20, 22)
	_tilt_panel.add_child(_tilt_needle)
	_tilt_status = Label.new()
	_tilt_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tilt_status.text = "AUTO • TILT STEER"
	_tilt_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tilt_status.position = Vector2(0, 40)
	_tilt_status.size = Vector2(264, 20)
	_tilt_status.add_theme_font_size_override("font_size", 13)
	_tilt_status.add_theme_color_override("font_color", Color(0.84, 0.96, 1.0))
	_tilt_status.add_theme_constant_override("outline_size", 3)
	_tilt_status.add_theme_color_override("font_outline_color", Color(0.03, 0.08, 0.22))
	_tilt_panel.add_child(_tilt_status)
	var btn_brake: = _make_pill_btn("BRAKE", Color(0.86, 0.18, 0.22, 0.78), 18)
	btn_brake.anchor_left = 0.0 ; btn_brake.anchor_right = 0.0
	btn_brake.anchor_top = 1.0 ; btn_brake.anchor_bottom = 1.0
	btn_brake.offset_left = 198 ; btn_brake.offset_right = 310
	btn_brake.offset_top = -104 ; btn_brake.offset_bottom = -42
	_bind_hold(btn_brake, func(v): brake_pressed = v)
	add_child(btn_brake)
	var btn_drift: = _make_pill_btn("DRIFT", Color(0.95, 0.62, 0.08, 0.82), 18)
	btn_drift.anchor_left = 1.0 ; btn_drift.anchor_right = 1.0
	btn_drift.anchor_top = 1.0 ; btn_drift.anchor_bottom = 1.0
	btn_drift.offset_left = -310 ; btn_drift.offset_right = -198
	btn_drift.offset_top = -104 ; btn_drift.offset_bottom = -42
	_bind_hold(btn_drift, func(v): drift_pressed = v)
	add_child(btn_drift)
	_btn_boost = _make_pill_btn("NITRO", Color(0.08, 0.68, 0.98, 0.88), 18)
	_btn_boost.anchor_left = 1.0 ; _btn_boost.anchor_right = 1.0
	_btn_boost.anchor_top = 1.0 ; _btn_boost.anchor_bottom = 1.0
	_btn_boost.offset_left = -182 ; _btn_boost.offset_right = -54
	_btn_boost.offset_top = -238 ; _btn_boost.offset_bottom = -182
	_bind_hold(_btn_boost, func(v): boost_pressed = v)
	add_child(_btn_boost)
	_boost_bar = ProgressBar.new()
	_boost_bar.min_value = 0.0
	_boost_bar.max_value = 100.0
	_boost_bar.value = 65.0
	_boost_bar.show_percentage = false
	_boost_bar.anchor_left = 1.0 ; _boost_bar.anchor_right = 1.0
	_boost_bar.anchor_top = 1.0 ; _boost_bar.anchor_bottom = 1.0
	_boost_bar.offset_left = -182 ; _boost_bar.offset_right = -54
	_boost_bar.offset_top = -179 ; _boost_bar.offset_bottom = -170
	var bg: = StyleBoxFlat.new() ; bg.bg_color = Color(0.04, 0.12, 0.28, 0.65) ; bg.set_corner_radius_all(4)
	var fill: = StyleBoxFlat.new() ; fill.bg_color = Color(0.24, 0.9, 1.0) ; fill.set_corner_radius_all(4)
	_boost_bar.add_theme_stylebox_override("background", bg)
	_boost_bar.add_theme_stylebox_override("fill", fill)
	add_child(_boost_bar)
	_btn_cam = _make_pill_btn("CHASE", Color(0.08, 0.22, 0.48, 0.78), 14)
	_btn_cam.anchor_left = 0.0 ; _btn_cam.anchor_right = 0.0
	_btn_cam.anchor_top = 1.0 ; _btn_cam.anchor_bottom = 1.0
	_btn_cam.offset_left = 54 ; _btn_cam.offset_right = 148
	_btn_cam.offset_top = -232 ; _btn_cam.offset_bottom = -188
	_btn_cam.pressed.connect(func(): camera_toggled.emit())
	add_child(_btn_cam)
	_btn_mode = _make_pill_btn("TILT", Color(0.14, 0.44, 0.56, 0.78), 14)
	_btn_mode.anchor_left = 0.0 ; _btn_mode.anchor_right = 0.0
	_btn_mode.anchor_top = 1.0 ; _btn_mode.anchor_bottom = 1.0
	_btn_mode.offset_left = 156 ; _btn_mode.offset_right = 244
	_btn_mode.offset_top = -232 ; _btn_mode.offset_bottom = -188
	_btn_mode.pressed.connect(func(): control_mode_toggled.emit())
	add_child(_btn_mode)
	refresh_control_mode_ui()
	var fx_script: GDScript = load("res://scripts/race_fx.gd")
	if fx_script != null and fx_script.can_instantiate():
		add_child(fx_script.new())
func refresh_control_mode_ui() -> void:
	var is_touch: bool = (GameState.control_mode == 1)
	if _btn_left != null:
		_btn_left.visible = is_touch
	if _btn_right != null:
		_btn_right.visible = is_touch
	if _tilt_panel != null:
		_tilt_panel.visible = true
	if _btn_mode != null:
		_btn_mode.text = "TOUCH" if is_touch else "TILT"
	if _btn_cam != null:
		_btn_cam.text = "POV" if GameState.camera_mode == 1 else "CHASE"
func update_tilt_indicator(steer_val: float, tilt_mode: bool, has_sensor: bool) -> void:
	if _tilt_needle != null:
		_tilt_needle.position.x = 122.0 + clampf(steer_val, -1.0, 1.0) * 114.0
		_tilt_needle.color = Color(1.0, 0.84, 0.16, 0.96) if abs(steer_val) > 0.6 else Color(0.28, 0.92, 1.0, 0.95)
	if _tilt_status != null:
		if not tilt_mode:
			_tilt_status.text = "AUTO • TOUCH STEER"
		elif has_sensor:
			_tilt_status.text = "AUTO • TILT STEER"
		else:
			_tilt_status.text = "AUTO • NO SENSOR (A/D or TOUCH)"
func refresh_auto_accel_ui() -> void:
	refresh_control_mode_ui()
func update_boost_meter(ratio: float) -> void:
	if _boost_bar != null:
		_boost_bar.value = ratio * 100.0
	if _btn_boost != null:
		_btn_boost.modulate = Color(1.0, 1.0, 1.0, 1.0) if ratio >= 0.18 else Color(0.7, 0.7, 0.75, 0.55)
func _bind_hold(btn: Button, setter: Callable) -> void:
	_holds.append([btn, setter])
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_uses_touch = true
		if event.pressed:
			_touches[event.index] = event.position
		else:
			_touches.erase(event.index)
	elif event is InputEventScreenDrag:
		_touches[event.index] = event.position
func _process(_delta: float) -> void:
	for h in _holds:
		var btn: Button = h[0]
		var setter: Callable = h[1]
		setter.call(_is_held(btn))
func _is_held(btn: Button) -> bool:
	if not btn.is_visible_in_tree():
		return false
	if not _uses_touch:
		return btn.is_pressed()
	var area: Rect2 = btn.get_global_rect()
	if btn == _btn_left or btn == _btn_right:
		area = area.grow_individual(20.0, 0.0, 20.0, 40.0)
	for point in _touches.values():
		if area.has_point(point):
			return true
	return false
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_touches.clear()
func _make_circle_btn(symbol: String, sz: Vector2, font_sz: int) -> Button:
	var b: = Button.new()
	b.text = symbol
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color(1, 1, 1, 0.96))
	var normal: = StyleBoxFlat.new()
	normal.bg_color = Color(0.16, 0.34, 0.64, 0.48)
	normal.border_color = Color(1, 1, 1, 0.86)
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(int(sz.x * 0.5))
	var pressed: = normal.duplicate()
	pressed.bg_color = Color(0.18, 0.62, 1.0, 0.72)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	return b
func _make_pill_btn(label: String, bg_col: Color, font_sz: int) -> Button:
	var b: = Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", Color.WHITE)
	var st: = StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = Color(1, 1, 1, 0.78)
	st.set_border_width_all(2)
	st.set_corner_radius_all(20)
	var pr: = st.duplicate()
	pr.bg_color = bg_col.lightened(0.22)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st)
	b.add_theme_stylebox_override("pressed", pr)
	return b
