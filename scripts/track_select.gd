extends Control
var _diff_btn: Button
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
func _build_ui() -> void:
	var bg: = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.14, 0.34)
	add_child(bg)
	var top: = HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24 ; top.offset_right = -24 ; top.offset_top = 16 ; top.offset_bottom = 70
	top.add_theme_constant_override("separation", 14)
	add_child(top)
	var back: = Button.new() ; back.text = "← MENU" ; back.custom_minimum_size = Vector2(115, 46)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	top.add_child(back)
	var ttl: = Label.new()
	ttl.text = "SELECT TRACK  •  " + GameState.get_mode_name(GameState.selected_mode)
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 28) ; ttl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.24))
	top.add_child(ttl)
	_diff_btn = Button.new()
	_diff_btn.text = "AI: " + GameState.get_difficulty_name(GameState.selected_difficulty)
	_diff_btn.custom_minimum_size = Vector2(150, 46)
	_diff_btn.pressed.connect(func():
		GameState.selected_difficulty = ((int(GameState.selected_difficulty) + 1) % 3) as GameState.Difficulty
		_diff_btn.text = "AI: " + GameState.get_difficulty_name(GameState.selected_difficulty))
	top.add_child(_diff_btn)
	var scroll: = ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24 ; scroll.offset_right = -24 ; scroll.offset_top = 82 ; scroll.offset_bottom = -20
	add_child(scroll)
	var grid: = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	var unlocked_count: = SaveManager.get_unlocked_tracks()
	for t in TrackData.get_all_tracks():
		var idx: = int(t["id"])
		var rec: = SaveManager.get_track_record(idx)
		var is_unlocked: = (idx < unlocked_count) or (GameState.selected_mode != GameState.GameMode.CHAMPIONSHIP)
		var card: = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cst: = StyleBoxFlat.new()
		cst.bg_color = Color(0.08, 0.22, 0.5, 0.94) if is_unlocked else Color(0.06, 0.1, 0.2, 0.78)
		cst.border_color = t["beam_color"] if is_unlocked else Color(0.32, 0.38, 0.48)
		cst.set_border_width_all(3 if is_unlocked else 2)
		cst.set_corner_radius_all(16) ; cst.set_content_margin_all(14)
		card.add_theme_stylebox_override("panel", cst)
		grid.add_child(card)
		var h: = HBoxContainer.new() ; h.add_theme_constant_override("separation", 14) ; card.add_child(h)
		var info: = VBoxContainer.new() ; info.size_flags_horizontal = Control.SIZE_EXPAND_FILL ; h.add_child(info)
		var name_l: = Label.new()
		name_l.text = "%02d. %s" % [idx + 1, t["name"]]
		name_l.add_theme_font_size_override("font_size", 22)
		name_l.add_theme_color_override("font_color", Color.WHITE if is_unlocked else Color(0.55, 0.6, 0.68))
		info.add_child(name_l)
		var sub_l: = Label.new()
		sub_l.text = "%s  •  %s  •  %d Laps" % [t["subtitle"], t["difficulty_label"], int(t["laps"])]
		sub_l.add_theme_font_size_override("font_size", 14)
		sub_l.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
		info.add_child(sub_l)
		var stars_s: = ""
		for s in range(3):
			stars_s += "★" if s < int(rec["stars"]) else "☆"
		var rec_l: = Label.new()
		rec_l.text = "%s   Best: %s" % [stars_s, GameState.format_time(float(rec["best_race"]))]
		rec_l.add_theme_font_size_override("font_size", 15)
		rec_l.add_theme_color_override("font_color", Color(1.0, 0.84, 0.22))
		info.add_child(rec_l)
		var btn: = Button.new()
		btn.custom_minimum_size = Vector2(118, 56)
		btn.add_theme_font_size_override("font_size", 18)
		btn.text = "RACE ▶" if is_unlocked else "LOCKED"
		btn.disabled = not is_unlocked
		btn.pressed.connect(func(): GameState.start_race(idx, GameState.selected_mode, true))
		h.add_child(btn)
