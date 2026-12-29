extends Control
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var res: = GameState.last_race_results
	if res.is_empty():
		res = { "track_index": 0, "track_name": "Snow Village Circuit", "mode": "CHAMPIONSHIP", "position": 1, "race_time": 62.4, "best_lap": 30.1, "coins_earned": 180, "crystals_earned": 6, "new_achievements": ["first_race", "first_win"], "standings": [{ "pos": 1, "name": "LACHU", "is_player": true, "time": 62.4, "coins": 24 }, { "pos": 2, "name": "AVA", "is_player": false, "time": 63.8, "coins": 19 }, { "pos": 3, "name": "KAEL", "is_player": false, "time": 66.2, "coins": 14 }, { "pos": 4, "name": "MIRA", "is_player": false, "time": 69.5, "coins": 11 },], }
	var pos: = int(res.get("position", 1))
	var bg: = ColorRect.new() ; bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.14, 0.36) if pos <= 3 else Color(0.1, 0.1, 0.22)
	add_child(bg)
	var card: = PanelContainer.new()
	card.anchor_left = 0.5 ; card.anchor_right = 0.5
	card.anchor_top = 0.5 ; card.anchor_bottom = 0.5
	card.offset_left = -410 ; card.offset_right = 410
	card.offset_top = -238 ; card.offset_bottom = 238
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.13, 0.32, 0.94)
	st.border_color = Color(1.0, 0.84, 0.18) if pos == 1 else Color(0.45, 0.8, 1.0)
	st.set_border_width_all(4) ; st.set_corner_radius_all(24) ; st.set_content_margin_all(24)
	card.add_theme_stylebox_override("panel", st)
	add_child(card)
	var v: = VBoxContainer.new() ; v.add_theme_constant_override("separation", 12) ; card.add_child(v)
	var suffix: String = ["ST", "ND", "RD", "TH"][clampi(pos - 1, 0, 3)]
	var headline: = Label.new()
	headline.text = "%d%s PLACE — %s" % [pos, suffix, "VICTORY!" if pos == 1 else("PODIUM!" if pos <= 3 else "FINISH")]
	headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline.add_theme_font_size_override("font_size", 40)
	headline.add_theme_color_override("font_color", Color(1.0, 0.86, 0.18) if pos <= 3 else Color(0.84, 0.9, 1.0))
	v.add_child(headline)
	var sub: = Label.new()
	sub.text = "%s  •  %s  •  Time: %s  •  Best Lap: %s" % [res.get("track_name", ""), res.get("mode", ""), GameState.format_time(float(res.get("race_time", 0.0))), GameState.format_time(float(res.get("best_lap", 0.0))),]
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	v.add_child(sub)
	var sbox: = VBoxContainer.new() ; sbox.add_theme_constant_override("separation", 6) ; v.add_child(sbox)
	for sr in res.get("standings", []):
		var row: = PanelContainer.new()
		var rst: = StyleBoxFlat.new()
		rst.bg_color = Color(0.14, 0.34, 0.72, 0.85) if sr.get("is_player", false) else Color(0.08, 0.16, 0.34, 0.75)
		rst.set_corner_radius_all(10) ; rst.set_content_margin_all(8)
		row.add_theme_stylebox_override("panel", rst)
		var l: = Label.new()
		l.text = "#%d    %-10s    %s    🪙 %d" % [int(sr["pos"]), sr["name"], GameState.format_time(float(sr["time"])), int(sr["coins"])]
		l.add_theme_font_size_override("font_size", 19)
		l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.35) if sr.get("is_player", false) else Color.WHITE)
		row.add_child(l)
		sbox.add_child(row)
	var rewards: = Label.new()
	rewards.text = "REWARDS:  +%d Gold Coins   •   +%d Purple Crystals" % [int(res.get("coins_earned", 0)), int(res.get("crystals_earned", 0))]
	rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rewards.add_theme_font_size_override("font_size", 22)
	rewards.add_theme_color_override("font_color", Color(0.55, 1.0, 0.75))
	v.add_child(rewards)
	var new_ach: Array = res.get("new_achievements", [])
	if not new_ach.is_empty():
		var al: = Label.new()
		al.text = "🏆 Achievement Unlocked: " + ", ".join(new_ach)
		al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		al.add_theme_color_override("font_color", Color(1.0, 0.84, 0.22))
		v.add_child(al)
	var btns: = HBoxContainer.new() ; btns.add_theme_constant_override("separation", 12) ; btns.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(btns)
	var t_idx: = int(res.get("track_index", 0))
	if t_idx < 9 and pos <= 3:
		var bn: = Button.new() ; bn.text = "NEXT TRACK ▶" ; bn.custom_minimum_size = Vector2(180, 54) ; bn.add_theme_font_size_override("font_size", 19)
		bn.pressed.connect(func(): GameState.start_race(t_idx + 1, GameState.selected_mode, true))
		btns.add_child(bn)
	elif t_idx == 9 and pos == 1 and not SaveManager.has_seen_story("epilogue"):
		var be: = Button.new() ; be.text = "WATCH FINALE ✦" ; be.custom_minimum_size = Vector2(200, 54) ; be.add_theme_font_size_override("font_size", 19)
		be.pressed.connect(func():
			GameState.pending_story_chapter = "epilogue"
			GameState.return_scene_after_story = "res://scenes/MainMenu.tscn"
			get_tree().change_scene_to_file("res://scenes/StoryIntro.tscn"))
		btns.add_child(be)
	var br: = Button.new() ; br.text = "RETRY" ; br.custom_minimum_size = Vector2(130, 54) ; br.add_theme_font_size_override("font_size", 18)
	br.pressed.connect(func(): GameState.start_race(t_idx, GameState.selected_mode, false))
	btns.add_child(br)
	var bg_btn: = Button.new() ; bg_btn.text = "GARAGE" ; bg_btn.custom_minimum_size = Vector2(130, 54) ; bg_btn.add_theme_font_size_override("font_size", 18)
	bg_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Garage.tscn"))
	btns.add_child(bg_btn)
	var bm: = Button.new() ; bm.text = "MENU" ; bm.custom_minimum_size = Vector2(130, 54) ; bm.add_theme_font_size_override("font_size", 18)
	bm.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	btns.add_child(bm)
