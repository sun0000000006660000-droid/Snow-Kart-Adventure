extends Control
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var ch_id: = GameState.pending_story_chapter
	var ch: = GameState.get_story_chapter(ch_id)
	if ch.is_empty():
		ch = GameState.STORY_CHAPTERS[0]
	SaveManager.mark_story_seen(str(ch["id"]))
	var bg: = ColorRect.new() ; bg.set_anchors_preset(Control.PRESET_FULL_RECT) ; bg.color = Color(0.03, 0.08, 0.22)
	add_child(bg)
	var h: = HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 48 ; h.offset_right = -48 ; h.offset_top = 48 ; h.offset_bottom = -48
	h.add_theme_constant_override("separation", 36)
	add_child(h)
	var art: = TextureRect.new()
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.size_flags_stretch_ratio = 1.05
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(ch["portrait"]):
		art.texture = load(ch["portrait"])
	h.add_child(art)
	var panel: = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var st: = StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.14, 0.36, 0.94)
	st.border_color = Color(1.0, 0.82, 0.22)
	st.set_border_width_all(3) ; st.set_corner_radius_all(22) ; st.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", st)
	h.add_child(panel)
	var v: = VBoxContainer.new() ; v.add_theme_constant_override("separation", 16)
	panel.add_child(v)
	var spk: = Label.new() ; spk.text = "✦ " + ch["speaker"]
	spk.add_theme_font_size_override("font_size", 18) ; spk.add_theme_color_override("font_color", Color(0.45, 0.86, 1.0))
	v.add_child(spk)
	var ttl: = Label.new() ; ttl.text = ch["title"]
	ttl.add_theme_font_size_override("font_size", 36) ; ttl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.22))
	v.add_child(ttl)
	var body: = Label.new() ; body.text = ch["body"]
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 21)
	body.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	v.add_child(body)
	var btns: = HBoxContainer.new() ; btns.add_theme_constant_override("separation", 14)
	v.add_child(btns)
	var go: = Button.new() ; go.text = "CONTINUE ▶" ; go.custom_minimum_size = Vector2(210, 56) ; go.add_theme_font_size_override("font_size", 22)
	go.pressed.connect(func(): get_tree().change_scene_to_file(GameState.return_scene_after_story))
	btns.add_child(go)
