class_name ModelBuilder
extends RefCounted
static var _tex_cache: Dictionary = { }
static func _load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_tex_cache[path] = t
		return t
	return null
static func make_std_mat(color: Color, roughness: float = 0.65, metallic: float = 0.0, tex_path: String = "", emit: Color = Color(0, 0, 0), emit_energy: float = 0.0) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if tex_path != "":
		var t: = _load_tex(tex_path)
		if t != null:
			m.albedo_texture = t
	if emit_energy > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_energy
	return m
static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, name_str: String = "") -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if name_str != "":
		mi.name = name_str
	parent.add_child(mi)
	return mi
static func _add_quad(parent: Node3D, size_v: Vector2, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var qm: = QuadMesh.new()
	qm.size = size_v
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi
static func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, segs: int = 12, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi
static func _add_sphere(parent: Node3D, r: float, pos: Vector3, mat: Material, scale_v: Vector3 = Vector3.ONE, segs: int = 12) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = segs
	sm.rings = max(6, segs / 2)
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale_v
	parent.add_child(mi)
	return mi
static func build_kart(char_id: String, kart_id: String, paint_override: Color = Color(-1, -1, -1), wheel_style: Dictionary = { }, show_shadow_pet: bool = false) -> Dictionary:
	var kart_def: Dictionary = GameState.KARTS.get(kart_id, GameState.KARTS["sun_striker"])
	var body_color: Color = paint_override if paint_override.r >= 0.0 else kart_def["base_color"]
	var trim_color: Color = kart_def["trim_color"]
	var glow_color: Color = kart_def["glow_color"]
	var emblem: String = str(kart_def["emblem"])
	var root: = Node3D.new()
	root.name = "KartVisual"
	var body: = Node3D.new()
	body.name = "ChassisSuspension"
	root.add_child(body)
	var mat_body: = make_std_mat(body_color, 0.24, 0.35)
	mat_body.clearcoat_enabled = true
	mat_body.clearcoat = 0.65
	var mat_trim: = make_std_mat(trim_color, 0.58, 0.25)
	var mat_glow: = make_std_mat(glow_color, 0.15, 0.0, "", glow_color, 2.6)
	var mat_brake: = make_std_mat(Color(1.0, 0.12, 0.12), 0.2, 0.0, "", Color(1.0, 0.1, 0.1), 2.4)
	var mat_metal: = make_std_mat(Color(0.68, 0.72, 0.78), 0.32, 0.85)
	var mat_seat: = make_std_mat(Color(0.11, 0.12, 0.15), 0.82, 0.05)
	_add_box(body, Vector3(1.42, 0.14, 2.38), Vector3(0, 0.34, 0.0), mat_trim)
	_add_box(body, Vector3(0.32, 0.26, 1.48), Vector3(-0.72, 0.48, 0.1), mat_body, Vector3(0, 4, -8))
	_add_box(body, Vector3(0.32, 0.26, 1.48), Vector3(0.72, 0.48, 0.1), mat_body, Vector3(0, -4, 8))
	_add_box(body, Vector3(0.28, 0.12, 1.32), Vector3(-0.74, 0.36, 0.1), mat_trim)
	_add_box(body, Vector3(0.28, 0.12, 1.32), Vector3(0.74, 0.36, 0.1), mat_trim)
	_add_box(body, Vector3(1.02, 0.24, 1.02), Vector3(0, 0.56, -0.78), mat_body, Vector3(14, 0, 0))
	_add_box(body, Vector3(0.74, 0.18, 0.82), Vector3(0, 0.62, -0.76), mat_trim, Vector3(15, 0, 0))
	_add_box(body, Vector3(0.56, 0.12, 0.9), Vector3(0, 0.65, -0.78), mat_body, Vector3(15, 0, 0))
	_add_box(body, Vector3(1.26, 0.16, 0.24), Vector3(0, 0.36, -1.26), mat_trim)
	_add_box(body, Vector3(0.34, 0.075, 0.1), Vector3(-0.42, 0.46, -1.25), mat_glow, Vector3(0, 12, -10))
	_add_box(body, Vector3(0.34, 0.075, 0.1), Vector3(0.42, 0.46, -1.25), mat_glow, Vector3(0, -12, 10))
	_add_sphere(body, 0.06, Vector3(-0.32, 0.34, -1.33), mat_glow, Vector3(1, 1, 0.5), 8)
	_add_sphere(body, 0.06, Vector3(0.32, 0.34, -1.33), mat_glow, Vector3(1, 1, 0.5), 8)
	_add_box(body, Vector3(1.3, 0.34, 0.88), Vector3(0, 0.54, 0.78), mat_body)
	_add_box(body, Vector3(0.96, 0.26, 0.72), Vector3(0, 0.72, 0.84), mat_body, Vector3(-16, 0, 0))
	_add_box(body, Vector3(0.42, 0.28, 0.52), Vector3(-0.56, 0.52, 1.04), mat_trim, Vector3(-8, -6, 0))
	_add_box(body, Vector3(0.42, 0.28, 0.52), Vector3(0.56, 0.52, 1.04), mat_trim, Vector3(-8, 6, 0))
	_add_box(body, Vector3(0.36, 0.09, 0.08), Vector3(-0.54, 0.5, 1.3), mat_glow, Vector3(0, 0, -12))
	_add_box(body, Vector3(0.36, 0.09, 0.08), Vector3(0.54, 0.5, 1.3), mat_glow, Vector3(0, 0, 12))
	var brake_bar: = _add_box(body, Vector3(0.36, 0.06, 0.07), Vector3(0, 0.44, 1.28), mat_brake, Vector3.ZERO, "BrakeBar")
	_add_cyl(body, 0.11, 0.13, 0.32, Vector3(-0.28, 0.6, 1.18), mat_metal, 10, Vector3(90, 0, 0))
	_add_cyl(body, 0.11, 0.13, 0.32, Vector3(0.28, 0.6, 1.18), mat_metal, 10, Vector3(90, 0, 0))
	_add_box(body, Vector3(0.08, 0.26, 0.22), Vector3(-0.46, 0.84, 1.06), mat_trim, Vector3(-18, 0, 0))
	_add_box(body, Vector3(0.08, 0.26, 0.22), Vector3(0.46, 0.84, 1.06), mat_trim, Vector3(-18, 0, 0))
	_add_box(body, Vector3(1.26, 0.06, 0.28), Vector3(0, 0.96, 1.12), mat_body, Vector3(-12, 0, 0))
	var emb_path: = "res://assets/textures/emblem_sun.png" if emblem == "sun" else "res://assets/textures/emblem_moon.png"
	var emb_mat: = make_std_mat(Color.WHITE, 0.35, 0.1, emb_path)
	emb_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	emb_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_quad(body, Vector2(0.54, 0.54), Vector3(0, 0.745, -0.78), emb_mat, Vector3(-75, 0, 0))
	_add_quad(body, Vector2(0.56, 0.56), Vector3(0, 0.905, 0.82), emb_mat, Vector3(-106, 0, 0))
	_add_box(body, Vector3(0.76, 0.16, 0.64), Vector3(0, 0.46, 0.12), mat_seat)
	_add_box(body, Vector3(0.74, 0.54, 0.16), Vector3(0, 0.74, 0.42), mat_seat, Vector3(-12, 0, 0))
	_add_cyl(body, 0.045, 0.055, 0.52, Vector3(0, 0.72, -0.34), mat_trim, 8, Vector3(50, 0, 0))
	var steer_pivot: = Node3D.new()
	steer_pivot.position = Vector3(0, 0.9, -0.22)
	steer_pivot.rotation_degrees = Vector3(38, 0, 0)
	body.add_child(steer_pivot)
	var torus: = MeshInstance3D.new()
	var tm: = TorusMesh.new()
	tm.inner_radius = 0.16
	tm.outer_radius = 0.22
	tm.rings = 16
	tm.ring_segments = 10
	torus.mesh = tm
	torus.material_override = mat_seat
	steer_pivot.add_child(torus)
	_add_box(steer_pivot, Vector3(0.32, 0.04, 0.04), Vector3.ZERO, mat_metal)
	var w_scale: = float(wheel_style.get("scale", 1.0))
	var rim_col: Color = wheel_style.get("rim_color", glow_color)
	var mat_tire: = make_std_mat(Color(0.14, 0.16, 0.2), 0.85, 0.05, "res://assets/textures/tire_tread.png")
	var mat_rim: = make_std_mat(Color(0.24, 0.26, 0.3), 0.35, 0.78)
	var mat_rim_glow: = make_std_mat(rim_col, 0.25, 0.2, "", rim_col, 1.5)
	var wheel_specs: = [{ "pos": Vector3(-0.88, 0.34, -0.78), "front": true, "r": 0.34 * w_scale, "w": 0.38 * w_scale }, { "pos": Vector3(0.88, 0.34, -0.78), "front": true, "r": 0.34 * w_scale, "w": 0.38 * w_scale }, { "pos": Vector3(-0.96, 0.4, 0.78), "front": false, "r": 0.41 * w_scale, "w": 0.52 * w_scale }, { "pos": Vector3(0.96, 0.4, 0.78), "front": false, "r": 0.41 * w_scale, "w": 0.52 * w_scale },]
	var front_pivots: Array = []
	var wheel_spins: Array = []
	for ws in wheel_specs:
		var pivot: = Node3D.new()
		pivot.position = ws["pos"]
		root.add_child(pivot)
		var sign_x: = -1.0 if ws["pos"].x < 0.0 else 1.0
		_add_box(body, Vector3(0.32, 0.07, 0.08), Vector3(ws["pos"].x - sign_x * 0.24, ws["pos"].y, ws["pos"].z), mat_metal)
		var spin: = Node3D.new()
		pivot.add_child(spin)
		_add_cyl(spin, ws["r"], ws["r"], ws["w"], Vector3.ZERO, mat_tire, 18, Vector3(0, 0, 90))
		_add_cyl(spin, ws["r"] * 0.62, ws["r"] * 0.62, ws["w"] + 0.02, Vector3.ZERO, mat_rim, 14, Vector3(0, 0, 90))
		_add_cyl(spin, ws["r"] * 0.46, ws["r"] * 0.46, ws["w"] + 0.04, Vector3.ZERO, mat_rim_glow, 12, Vector3(0, 0, 90))
		_add_cyl(spin, ws["r"] * 0.18, ws["r"] * 0.18, ws["w"] + 0.06, Vector3.ZERO, mat_metal, 8, Vector3(0, 0, 90))
		if ws["front"]:
			front_pivots.append(pivot)
		wheel_spins.append(spin)
	var driver: = build_driver(char_id)
	driver["root"].position = Vector3(0, 0.56, 0.12)
	body.add_child(driver["root"])
	if show_shadow_pet and char_id != "shadow":
		var pet: = build_shadow_husky(0.46)
		pet.position = Vector3(0.0, 0.88, 0.72)
		body.add_child(pet)
	var flames: Array = []
	var mat_flame: = make_std_mat(glow_color, 0.1, 0.0, "", glow_color, 4.5)
	mat_flame.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_flame.albedo_color = Color(glow_color.r, glow_color.g, glow_color.b, 0.85)
	for fx in [-0.28, 0.28]:
		var fm: = _add_cyl(body, 0.01, 0.12, 0.85, Vector3(fx, 0.6, 1.66), mat_flame, 8, Vector3(90, 0, 0))
		fm.visible = false
		flames.append(fm)
	return { "root": root, "chassis": body, "steer_wheel": steer_pivot, "front_pivots": front_pivots, "wheel_spins": wheel_spins, "driver_head": driver["head"], "hair_pivot": driver["hair"], "flames": flames, "brake_bar": brake_bar, }
static func build_driver(char_id: String) -> Dictionary:
	var root: = Node3D.new()
	root.name = "Driver_" + char_id
	if char_id == "shadow":
		var husky: = build_shadow_husky(0.76)
		husky.position = Vector3(0, 0.22, 0.05)
		root.add_child(husky)
		return { "root": root, "head": husky, "hair": husky }
	var jacket_col: = Color(0.99, 0.78, 0.05)
	var pack_col: = Color(0.32, 0.2, 0.11)
	var emblem_path: = "res://assets/textures/emblem_sun.png"
	var has_glasses: = false
	var has_clips: = false
	var skin_col: = Color(0.86, 0.66, 0.5)
	if char_id == "ava":
		jacket_col = Color(0.08, 0.24, 0.68)
		pack_col = Color(0.08, 0.1, 0.16)
		emblem_path = "res://assets/textures/emblem_moon.png"
		has_glasses = true
		has_clips = true
		skin_col = Color(0.9, 0.72, 0.58)
	elif char_id == "kael":
		jacket_col = Color(0.84, 0.16, 0.2)
		pack_col = Color(0.14, 0.14, 0.18)
	elif char_id == "mira":
		jacket_col = Color(0.06, 0.72, 0.68)
		pack_col = Color(0.1, 0.18, 0.26)
		emblem_path = "res://assets/textures/emblem_moon.png"
	var mat_jacket: = make_std_mat(jacket_col, 0.42, 0.05)
	var mat_black: = make_std_mat(Color(0.08, 0.09, 0.11), 0.78, 0.05)
	var mat_skin: = make_std_mat(skin_col, 0.62, 0.0)
	var mat_hair: = make_std_mat(Color(0.04, 0.025, 0.02), 0.84, 0.02)
	var mat_pack: = make_std_mat(pack_col, 0.72, 0.05)
	var mat_silver: = make_std_mat(Color(0.86, 0.9, 0.96), 0.22, 0.9)
	_add_box(root, Vector3(0.2, 0.18, 0.52), Vector3(-0.15, 0.08, -0.24), mat_black, Vector3(10, 6, 0))
	_add_box(root, Vector3(0.2, 0.18, 0.52), Vector3(0.15, 0.08, -0.24), mat_black, Vector3(10, -6, 0))
	_add_box(root, Vector3(0.42, 0.46, 0.26), Vector3(0, 0.34, 0.04), mat_jacket, Vector3(6, 0, 0))
	_add_box(root, Vector3(0.18, 0.38, 0.06), Vector3(0, 0.34, -0.09), mat_black, Vector3(6, 0, 0))
	_add_sphere(root, 0.16, Vector3(0, 0.54, 0.16), mat_jacket, Vector3(1.25, 0.65, 0.9), 10)
	_add_sphere(root, 0.045, Vector3(0, 0.44, -0.12), mat_silver, Vector3(0.9, 1.1, 0.3), 8)
	_add_box(root, Vector3(0.38, 0.4, 0.2), Vector3(0, 0.36, 0.24), mat_pack, Vector3(6, 0, 0))
	var emb_mat: = make_std_mat(Color.WHITE, 0.4, 0.1, emblem_path)
	emb_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	emb_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_quad(root, Vector2(0.3, 0.3), Vector3(0, 0.37, 0.382), emb_mat, Vector3(6, 0, 0))
	_add_box(root, Vector3(0.06, 0.36, 0.32), Vector3(-0.14, 0.4, 0.08), mat_pack)
	_add_box(root, Vector3(0.06, 0.36, 0.32), Vector3(0.14, 0.4, 0.08), mat_pack)
	_add_cyl(root, 0.075, 0.085, 0.46, Vector3(-0.24, 0.4, -0.16), mat_jacket, 8, Vector3(72, -16, 0))
	_add_cyl(root, 0.075, 0.085, 0.46, Vector3(0.24, 0.4, -0.16), mat_jacket, 8, Vector3(72, 16, 0))
	_add_sphere(root, 0.062, Vector3(-0.17, 0.34, -0.34), mat_skin, Vector3.ONE, 8)
	_add_sphere(root, 0.062, Vector3(0.17, 0.34, -0.34), mat_skin, Vector3.ONE, 8)
	var head: = Node3D.new()
	head.position = Vector3(0, 0.72, 0.02)
	root.add_child(head)
	_add_sphere(head, 0.21, Vector3.ZERO, mat_skin, Vector3(0.96, 1.04, 0.96), 14)
	var mat_eye: = make_std_mat(Color(0.08, 0.05, 0.04), 0.12, 0.0)
	var mat_glint: = make_std_mat(Color.WHITE, 0.05, 0.0, "", Color.WHITE, 1.2)
	var mat_blush: = make_std_mat(Color(0.92, 0.56, 0.52), 0.8, 0.0)
	for side in [-1.0, 1.0]:
		_add_sphere(head, 0.036, Vector3(side * 0.075, 0.02, -0.19), mat_eye, Vector3(1, 1.1, 0.5), 8)
		_add_sphere(head, 0.012, Vector3(side * 0.066, 0.035, -0.21), mat_glint, Vector3.ONE, 6)
		_add_sphere(head, 0.032, Vector3(side * 0.115, -0.04, -0.17), mat_blush, Vector3(1.2, 0.6, 0.3), 6)
	if has_glasses:
		var mat_gl: = make_std_mat(Color(0.15, 0.18, 0.24), 0.25, 0.85)
		for side in [-1.0, 1.0]:
			var frame: = MeshInstance3D.new()
			var fm: = TorusMesh.new()
			fm.inner_radius = 0.048
			fm.outer_radius = 0.058
			fm.rings = 14
			fm.ring_segments = 6
			frame.mesh = fm
			frame.material_override = mat_gl
			frame.position = Vector3(side * 0.076, 0.02, -0.215)
			frame.rotation_degrees = Vector3(90, 0, 0)
			head.add_child(frame)
		_add_box(head, Vector3(0.04, 0.012, 0.012), Vector3(0, 0.025, -0.22), mat_gl)
	var hair_pivot: = Node3D.new()
	head.add_child(hair_pivot)
	_add_sphere(hair_pivot, 0.225, Vector3(0, 0.1, 0.06), mat_hair, Vector3(1.06, 0.94, 1.08), 12)
	var curl_positions: = [Vector3(0.0, 0.04, 0.2), Vector3(-0.14, 0.06, 0.18), Vector3(0.14, 0.06, 0.18), Vector3(-0.2, -0.02, 0.12), Vector3(0.2, -0.02, 0.12), Vector3(-0.11, -0.1, 0.22), Vector3(0.11, -0.1, 0.22), Vector3(0.0, -0.12, 0.24), Vector3(-0.24, -0.14, 0.14), Vector3(0.24, -0.14, 0.14), Vector3(-0.18, -0.24, 0.18), Vector3(0.18, -0.24, 0.18), Vector3(0.0, -0.26, 0.22), Vector3(-0.28, -0.26, 0.1), Vector3(0.28, -0.26, 0.1), Vector3(-0.12, -0.34, 0.2), Vector3(0.12, -0.34, 0.2), Vector3(-0.22, 0.08, 0.0), Vector3(0.22, 0.08, 0.0), Vector3(-0.25, -0.06, 0.02), Vector3(0.25, -0.06, 0.02), Vector3(-0.27, -0.18, 0.0), Vector3(0.27, -0.18, 0.0), Vector3(-0.12, 0.26, -0.09), Vector3(0.02, 0.28, -0.1), Vector3(0.13, 0.25, -0.09),]
	for i in range(curl_positions.size()):
		var cp: Vector3 = curl_positions[i]
		var r: = 0.105 if char_id == "lachu" else 0.095
		if i >= curl_positions.size() - 3:
			r = 0.072
		_add_sphere(hair_pivot, r * 1.12, cp, mat_hair, Vector3(1.12, 1.48, 0.88), 10)
	if has_clips:
		var mat_clip: = make_std_mat(Color(0.22, 0.72, 1.0), 0.25, 0.2, "", Color(0.2, 0.65, 1.0), 1.4)
		_add_box(hair_pivot, Vector3(0.03, 0.08, 0.05), Vector3(-0.22, 0.14, -0.06), mat_clip, Vector3(0, 0, 20))
		_add_box(hair_pivot, Vector3(0.03, 0.08, 0.05), Vector3(0.22, 0.14, -0.06), mat_clip, Vector3(0, 0, -20))
	return { "root": root, "head": head, "hair": hair_pivot }
static func build_shadow_husky(scale_factor: float = 1.0) -> Node3D:
	var h: = Node3D.new()
	h.scale = Vector3.ONE * scale_factor
	var mat_grey: = make_std_mat(Color(0.42, 0.45, 0.5), 0.85, 0.0)
	var mat_white: = make_std_mat(Color(0.92, 0.94, 0.98), 0.82, 0.0)
	var mat_harness: = make_std_mat(Color(0.08, 0.09, 0.11), 0.55, 0.2)
	var mat_eye: = make_std_mat(Color(0.22, 0.78, 1.0), 0.15, 0.0, "", Color(0.25, 0.82, 1.0), 1.8)
	var mat_gold: = make_std_mat(Color(1.0, 0.78, 0.18), 0.25, 0.8, "", Color(1.0, 0.72, 0.12), 1.2)
	var mat_nose: = make_std_mat(Color(0.06, 0.06, 0.08), 0.25, 0.1)
	_add_sphere(h, 0.3, Vector3(0, 0.26, 0.08), mat_grey, Vector3(0.92, 0.9, 1.38), 10)
	_add_sphere(h, 0.26, Vector3(0, 0.3, -0.18), mat_white, Vector3(1.02, 0.96, 0.9), 10)
	_add_box(h, Vector3(0.56, 0.36, 0.42), Vector3(0, 0.3, -0.02), mat_harness)
	_add_cyl(h, 0.11, 0.11, 0.04, Vector3(0, 0.32, 0.22), mat_gold, 10, Vector3(90, 0, 0))
	_add_sphere(h, 0.24, Vector3(0, 0.58, -0.26), mat_grey, Vector3(1.0, 0.96, 1.05), 10)
	_add_sphere(h, 0.14, Vector3(0, 0.5, -0.44), mat_white, Vector3(0.88, 0.72, 1.1), 8)
	_add_sphere(h, 0.055, Vector3(0, 0.53, -0.56), mat_nose, Vector3(1.1, 0.85, 0.9), 8)
	for side in [-1.0, 1.0]:
		_add_cyl(h, 0.015, 0.085, 0.22, Vector3(side * 0.14, 0.8, -0.22), mat_grey, 6, Vector3(10, 0, side * -16))
		_add_sphere(h, 0.036, Vector3(side * 0.09, 0.62, -0.45), mat_eye, Vector3.ONE, 8)
	_add_cyl(h, 0.06, 0.12, 0.48, Vector3(0, 0.42, 0.52), mat_grey, 8, Vector3(45, 0, 0))
	return h
static func build_pine_tree(scale_f: float = 1.0, holiday_lights: bool = false) -> Node3D:
	var t: = Node3D.new()
	t.scale = Vector3.ONE * scale_f
	var mat_trunk: = make_std_mat(Color(0.32, 0.2, 0.12), 0.92, 0.0)
	var mat_needle: = make_std_mat(Color(0.03, 0.21, 0.11), 0.92, 0.0)
	var mat_snow: = make_std_mat(Color(0.84, 0.91, 0.98), 0.78, 0.0)
	_add_cyl(t, 0.22, 0.34, 2.2, Vector3(0, 1.1, 0), mat_trunk, 7)
	var tiers: = [{ "y": 2.3, "r": 2.2, "h": 2.4 }, { "y": 3.8, "r": 1.75, "h": 2.2 }, { "y": 5.2, "r": 1.25, "h": 2.0 }, { "y": 6.4, "r": 0.78, "h": 1.6 },]
	for tier in tiers:
		_add_cyl(t, 0.08, tier["r"], tier["h"], Vector3(0, tier["y"], 0), mat_needle, 9)
		_add_cyl(t, 0.06, tier["r"] * 0.86, tier["h"] * 0.38, Vector3(0, tier["y"] + tier["h"] * 0.3, 0), mat_snow, 9)
	if holiday_lights:
		var cols: = [Color(1.0, 0.2, 0.2), Color(1.0, 0.85, 0.15), Color(0.2, 0.85, 1.0), Color(0.25, 1.0, 0.4)]
		for i in range(6):
			var ang: = i * TAU / 6.0
			var c: Color = cols[i % cols.size()]
			var ml: = make_std_mat(c, 0.2, 0.0, "", c, 2.8)
			_add_sphere(t, 0.16, Vector3(cos(ang) * 1.45, 2.4 + (i % 3) * 1.2, sin(ang) * 1.45), ml, Vector3.ONE, 6)
		var star_m: = make_std_mat(Color(1, 0.9, 0.2), 0.2, 0.3, "", Color(1, 0.85, 0.15), 3.2)
		_add_sphere(t, 0.28, Vector3(0, 7.35, 0), star_m, Vector3(1, 1.3, 1), 6)
	return t
static func build_alpine_chalet(stories: int = 2, scale_f: float = 1.0) -> Node3D:
	var c: = Node3D.new()
	c.scale = Vector3.ONE * scale_f
	var mat_wood: = make_std_mat(Color(0.84, 0.72, 0.58), 0.85, 0.0, "res://assets/textures/wood_planks_albedo.png")
	var mat_dark_wood: = make_std_mat(Color(0.28, 0.16, 0.09), 0.9, 0.0)
	var mat_snow: = make_std_mat(Color(0.96, 0.98, 1.0), 0.7, 0.0)
	var mat_win: = make_std_mat(Color(1.0, 0.72, 0.22), 0.28, 0.0, "", Color(1.0, 0.62, 0.12), 1.35)
	var mat_stone: = make_std_mat(Color(0.45, 0.48, 0.52), 0.9, 0.0)
	var h: = 4.4 * stories
	_add_box(c, Vector3(8.0, h, 6.8), Vector3(0, h * 0.5, 0), mat_wood)
	_add_box(c, Vector3(8.4, 0.8, 7.2), Vector3(0, 0.4, 0), mat_stone)
	for sx in [-4.0, 4.0]:
		for sz in [-3.4, 3.4]:
			_add_box(c, Vector3(0.42, h, 0.42), Vector3(sx, h * 0.5, sz), mat_dark_wood)
	for st in range(stories):
		var wy: = 2.3 + st * 4.2
		for wx in [-2.2, 0.0, 2.2]:
			_add_box(c, Vector3(1.1, 1.4, 0.15), Vector3(wx, wy, 3.44), mat_win)
			_add_box(c, Vector3(1.1, 1.4, 0.15), Vector3(wx, wy, -3.44), mat_win)
		for wz in [-1.5, 1.5]:
			_add_box(c, Vector3(0.15, 1.4, 1.1), Vector3(-4.04, wy, wz), mat_win)
			_add_box(c, Vector3(0.15, 1.4, 1.1), Vector3(4.04, wy, wz), mat_win)
	_add_box(c, Vector3(9.4, 0.45, 5.2), Vector3(0, h + 1.35, 2.05), mat_dark_wood, Vector3(32, 0, 0))
	_add_box(c, Vector3(9.6, 0.45, 5.3), Vector3(0, h + 1.72, 2.05), mat_snow, Vector3(32, 0, 0))
	_add_box(c, Vector3(9.4, 0.45, 5.2), Vector3(0, h + 1.35, -2.05), mat_dark_wood, Vector3(-32, 0, 0))
	_add_box(c, Vector3(9.6, 0.45, 5.3), Vector3(0, h + 1.72, -2.05), mat_snow, Vector3(-32, 0, 0))
	_add_box(c, Vector3(1.2, 3.4, 1.2), Vector3(2.4, h + 2.4, -1.2), mat_stone)
	_add_box(c, Vector3(1.4, 0.35, 1.4), Vector3(2.4, h + 4.2, -1.2), mat_snow)
	return c
static func build_watchtower() -> Node3D:
	var w: = Node3D.new()
	var mat_wood: = make_std_mat(Color(0.84, 0.72, 0.58), 0.85, 0.0, "res://assets/textures/wood_planks_albedo.png")
	var mat_dark: = make_std_mat(Color(0.28, 0.16, 0.09), 0.9, 0.0)
	var mat_snow: = make_std_mat(Color(0.96, 0.98, 1.0), 0.7, 0.0)
	var mat_win: = make_std_mat(Color(1.0, 0.72, 0.22), 0.28, 0.0, "", Color(1.0, 0.62, 0.12), 1.35)
	for sx in [-2.2, 2.2]:
		for sz in [-2.2, 2.2]:
			_add_box(w, Vector3(0.5, 8.2, 0.5), Vector3(sx, 4.1, sz), mat_dark)
	_add_box(w, Vector3(5.8, 0.4, 5.8), Vector3(0, 7.6, 0), mat_wood)
	_add_box(w, Vector3(5.0, 3.4, 5.0), Vector3(0, 9.5, 0), mat_wood)
	for ang in [0, 90, 180, 270]:
		var holder: = Node3D.new()
		holder.rotation_degrees = Vector3(0, ang, 0)
		w.add_child(holder)
		_add_box(holder, Vector3(2.6, 1.3, 0.18), Vector3(0, 9.7, 2.52), mat_win)
	_add_cyl(w, 0.15, 4.6, 3.2, Vector3(0, 12.6, 0), mat_dark, 4, Vector3(0, 45, 0))
	_add_cyl(w, 0.14, 4.4, 1.6, Vector3(0, 13.5, 0), mat_snow, 4, Vector3(0, 45, 0))
	return w
static func build_snowman(scale_f: float = 1.0) -> Node3D:
	var s: = Node3D.new()
	s.scale = Vector3.ONE * scale_f
	var mat_snow: = make_std_mat(Color(0.82, 0.89, 0.97), 0.78, 0.0)
	var mat_coal: = make_std_mat(Color(0.08, 0.08, 0.1), 0.6, 0.0)
	var mat_red: = make_std_mat(Color(0.86, 0.12, 0.14), 0.75, 0.0)
	var mat_carrot: = make_std_mat(Color(0.98, 0.46, 0.06), 0.65, 0.0)
	var mat_twig: = make_std_mat(Color(0.3, 0.18, 0.09), 0.9, 0.0)
	_add_sphere(s, 1.05, Vector3(0, 0.92, 0), mat_snow, Vector3(1.06, 0.92, 1.06), 12)
	_add_sphere(s, 0.76, Vector3(0, 2.15, 0), mat_snow, Vector3(1.04, 0.96, 1.04), 12)
	_add_sphere(s, 0.56, Vector3(0, 3.16, 0), mat_snow, Vector3.ONE, 12)
	_add_cyl(s, 0.56, 0.62, 0.28, Vector3(0, 2.74, 0), mat_red, 12)
	_add_box(s, Vector3(0.24, 0.92, 0.12), Vector3(0.32, 2.34, 0.52), mat_red, Vector3(-12, 0, -14))
	_add_cyl(s, 0.72, 0.72, 0.1, Vector3(0, 3.6, 0), mat_coal, 12)
	_add_cyl(s, 0.44, 0.48, 0.68, Vector3(0, 3.96, 0), mat_coal, 12)
	_add_cyl(s, 0.48, 0.48, 0.12, Vector3(0, 3.7, 0), mat_red, 12)
	_add_cyl(s, 0.02, 0.09, 0.52, Vector3(0, 3.14, 0.68), mat_carrot, 8, Vector3(90, 0, 0))
	_add_sphere(s, 0.07, Vector3(-0.19, 3.3, 0.5), mat_coal, Vector3.ONE, 8)
	_add_sphere(s, 0.07, Vector3(0.19, 3.3, 0.5), mat_coal, Vector3.ONE, 8)
	for by in [1.75, 2.15, 2.48]:
		_add_sphere(s, 0.075, Vector3(0, by, 0.74), mat_coal, Vector3.ONE, 8)
	_add_cyl(s, 0.04, 0.06, 1.35, Vector3(-1.05, 2.35, 0), mat_twig, 6, Vector3(0, 0, 62))
	_add_cyl(s, 0.04, 0.06, 1.35, Vector3(1.05, 2.35, 0), mat_twig, 6, Vector3(0, 0, -62))
	return s
static func build_sun_citadel(scale_f: float = 1.0, beam_color: Color = Color(0.18, 0.78, 1.0)) -> Node3D:
	var c: = Node3D.new()
	c.scale = Vector3.ONE * scale_f
	var mat_stone: = make_std_mat(Color(0.56, 0.64, 0.76), 0.52, 0.35)
	var mat_dark: = make_std_mat(Color(0.24, 0.32, 0.46), 0.45, 0.55)
	var mat_glow: = make_std_mat(beam_color, 0.15, 0.0, "", beam_color, 3.5)
	_add_cyl(c, 36.0, 46.0, 14.0, Vector3(0, 7.0, 0), mat_stone, 20)
	_add_cyl(c, 26.0, 32.0, 16.0, Vector3(0, 18.0, 0), mat_dark, 20)
	_add_sphere(c, 24.0, Vector3(0, 26.0, 0), mat_stone, Vector3(1.0, 0.85, 1.0), 20)
	for ang in [0, 90, 180, 270]:
		var rad: = deg_to_rad(ang)
		_add_cyl(c, 6.0, 8.0, 14.0, Vector3(cos(rad) * 32.0, 14.0, sin(rad) * 32.0), mat_stone, 12)
		_add_sphere(c, 6.5, Vector3(cos(rad) * 32.0, 22.0, sin(rad) * 32.0), mat_glow, Vector3(1, 0.9, 1), 12)
	_add_cyl(c, 4.0, 9.0, 18.0, Vector3(0, 46.0, 0), mat_dark, 12)
	_add_sphere(c, 5.5, Vector3(0, 56.0, 0), mat_glow, Vector3.ONE, 12)
	var beam: = MeshInstance3D.new()
	var bm: = CylinderMesh.new()
	bm.top_radius = 2.6
	bm.bottom_radius = 5.4
	bm.height = 380.0
	bm.radial_segments = 14
	bm.cap_top = false
	bm.cap_bottom = false
	beam.mesh = bm
	beam.position = Vector3(0, 240.0, 0)
	var sh: = ShaderMaterial.new()
	if ResourceLoader.exists("res://assets/shaders/sun_beam.gdshader"):
		sh.shader = load("res://assets/shaders/sun_beam.gdshader")
		sh.set_shader_parameter("beam_color", Color(beam_color.r, beam_color.g, beam_color.b, 0.72))
		beam.material_override = sh
	else:
		beam.material_override = mat_glow
	c.add_child(beam)
	return c
static func build_finish_gantry(track_width: float) -> Node3D:
	var g: = Node3D.new()
	var half: = track_width * 0.5 + 1.6
	var mat_wood: = make_std_mat(Color(0.84, 0.72, 0.58), 0.85, 0.0, "res://assets/textures/wood_planks_albedo.png")
	var mat_fin: = make_std_mat(Color.WHITE, 0.72, 0.0, "res://assets/textures/finish_banner.png")
	mat_fin.cull_mode = BaseMaterial3D.CULL_DISABLED
	for sx in [-half, half]:
		_add_box(g, Vector3(0.95, 9.4, 0.95), Vector3(sx, 4.7, 0), mat_wood)
		_add_box(g, Vector3(0.55, 3.6, 0.55), Vector3(sx - sign(sx) * 1.15, 7.2, 0), mat_wood, Vector3(0, 0, sign(sx) * 42))
	_add_box(g, Vector3(track_width + 4.4, 0.75, 1.05), Vector3(0, 9.65, 0), mat_wood)
	_add_quad(g, Vector2(track_width + 3.4, 3.1), Vector3(0, 7.8, 0.0), mat_fin, Vector3(0, 180, 0))
	return g
static func build_banner_pole(is_moon: bool = false) -> Node3D:
	var b: = Node3D.new()
	var mat_wood: = make_std_mat(Color(0.46, 0.28, 0.14), 0.85, 0.0)
	var mat_flag: = make_std_mat(Color.WHITE, 0.55, 0.0, "res://assets/textures/banner_moon.png" if is_moon else "res://assets/textures/banner_sun.png")
	mat_flag.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add_cyl(b, 0.14, 0.18, 9.5, Vector3(0, 4.75, 0), mat_wood, 8)
	_add_cyl(b, 0.1, 0.1, 2.8, Vector3(1.2, 8.6, 0), mat_wood, 8, Vector3(0, 0, 90))
	_add_quad(b, Vector2(2.3, 4.6), Vector3(1.25, 6.2, 0), mat_flag, Vector3(0, 0, 0))
	return b
static func build_chevron_sign() -> Node3D:
	var s: = Node3D.new()
	var mat_wood: = make_std_mat(Color(0.42, 0.24, 0.12), 0.88, 0.0)
	var mat_chev: = make_std_mat(Color.WHITE, 0.45, 0.0, "res://assets/textures/chevron_red.png")
	_add_box(s, Vector3(0.22, 2.8, 0.22), Vector3(-1.1, 1.4, 0), mat_wood)
	_add_box(s, Vector3(0.22, 2.8, 0.22), Vector3(1.1, 1.4, 0), mat_wood)
	_add_box(s, Vector3(3.5, 1.75, 0.1), Vector3(0, 1.95, -0.05), mat_wood)
	_add_quad(s, Vector2(3.4, 1.65), Vector3(0, 1.95, 0.04), mat_chev, Vector3(0, 0, 0))
	return s
static func build_coin_mesh() -> Node3D:
	var n: = Node3D.new()
	var mat_gold: = make_std_mat(Color(1.0, 0.82, 0.14), 0.22, 0.85, "", Color(1.0, 0.72, 0.06), 0.55)
	var mat_face: = make_std_mat(Color.WHITE, 0.25, 0.4, "res://assets/textures/coin_icon.png", Color(1.0, 0.78, 0.12), 0.45)
	_add_cyl(n, 0.68, 0.68, 0.16, Vector3.ZERO, mat_gold, 18, Vector3(90, 0, 0))
	_add_cyl(n, 0.6, 0.6, 0.18, Vector3.ZERO, mat_face, 18, Vector3(90, 0, 0))
	return n
static func build_crystal_mesh() -> Node3D:
	var n: = Node3D.new()
	var mat_cry: = make_std_mat(Color(0.68, 0.12, 0.92), 0.18, 0.35, "", Color(0.62, 0.08, 0.88), 1.05)
	_add_cyl(n, 0.04, 0.58, 0.88, Vector3(0, 0.44, 0), mat_cry, 6)
	_add_cyl(n, 0.58, 0.04, 0.88, Vector3(0, -0.44, 0), mat_cry, 6)
	return n
