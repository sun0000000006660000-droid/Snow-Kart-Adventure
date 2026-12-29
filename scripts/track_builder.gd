class_name TrackBuilder
extends Node3D
var track_index: int = 0
var track_def: Dictionary = { }
var samples: Array = []
var half_width: float = 8.0
var ramps: Array = []
var boost_pads: Array = []
var hazards: Array = []
var checkpoints: Array = []
var collectibles_parent: Node3D
var snow_marks_parent: Node3D
var minimap_points: PackedVector2Array = PackedVector2Array()
var world_env: WorldEnvironment
var sun_light: DirectionalLight3D
var snow_particles: CPUParticles3D
var _is_built: bool = false
const SAMPLES_PER_SEG: = 18
func build(idx: int) -> void:
	if _is_built:
		return
	_is_built = true
	track_index = clampi(idx, 0, 9)
	track_def = TrackData.get_track(track_index)
	half_width = float(track_def["width"]) * 0.5
	collectibles_parent = Node3D.new()
	collectibles_parent.name = "Collectibles"
	add_child(collectibles_parent)
	snow_marks_parent = Node3D.new()
	snow_marks_parent.name = "SnowMarks"
	add_child(snow_marks_parent)
	_sample_closed_spline(track_def["points"])
	_build_minimap_points()
	_setup_environment()
	_build_road_and_rails()
	_build_terrain_and_mountains()
	_build_features()
	_build_biome_props()
	_build_checkpoints()
	_build_ambient_weather()
func get_point_count() -> int:
	return samples.size()
func get_half_width() -> float:
	return half_width
func get_sample(i: int) -> Dictionary:
	var n: = samples.size()
	if n == 0:
		return { "pos": Vector3.ZERO, "tangent": Vector3.FORWARD, "right": Vector3.RIGHT, "normal": Vector3.UP }
	return samples[(i % n + n) % n]
func _catmull_rom(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2: = t * t
	var t3: = t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
func _sample_closed_spline(pts: Array) -> void:
	samples.clear()
	var n: = pts.size()
	var raw_pts: Array = []
	for i in range(n):
		var p0: Vector3 = pts[(i - 1 + n) % n]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[(i + 1) % n]
		var p3: Vector3 = pts[(i + 2) % n]
		for s in range(SAMPLES_PER_SEG):
			var t: = float(s) / float(SAMPLES_PER_SEG)
			raw_pts.append(_catmull_rom(p0, p1, p2, p3, t))
	var m: = raw_pts.size()
	for i in range(m):
		var p_prev: Vector3 = raw_pts[(i - 1 + m) % m]
		var p_cur: Vector3 = raw_pts[i]
		var p_next: Vector3 = raw_pts[(i + 1) % m]
		var tan: = (p_next - p_prev).normalized()
		var right: = tan.cross(Vector3.UP).normalized()
		if right.length_squared() < 0.001:
			right = Vector3.RIGHT
		var normal: = right.cross(tan).normalized()
		if normal.y < 0.0:
			normal = -normal
		samples.append({ "pos": p_cur, "tangent": tan, "right": right, "normal": normal, })
func _build_minimap_points() -> void:
	minimap_points.clear()
	for i in range(0, samples.size(), 2):
		var p: Vector3 = samples[i]["pos"]
		minimap_points.append(Vector2(p.x, p.z))
func find_closest_point(pos: Vector3, hint_index: int = -1) -> Dictionary:
	var n: = samples.size()
	var best_i: = 0
	var best_d: = INF
	if hint_index >= 0:
		for off in range(-18, 22):
			var idx: = (hint_index + off + n) % n
			var sp: Vector3 = samples[idx]["pos"]
			var d: = Vector2(pos.x - sp.x, pos.z - sp.z).length_squared()
			if d < best_d:
				best_d = d
				best_i = idx
	if best_d > 900.0 or hint_index < 0:
		for idx in range(n):
			var sp: Vector3 = samples[idx]["pos"]
			var d: = Vector2(pos.x - sp.x, pos.z - sp.z).length_squared()
			if d < best_d:
				best_d = d
				best_i = idx
	var s: Dictionary = samples[best_i]
	var delta_v: Vector3 = pos - s["pos"]
	var lat: float = Vector3(delta_v.x, 0.0, delta_v.z).dot(s["right"])
	return { "index": best_i, "pos": s["pos"], "tangent": s["tangent"], "right": s["right"], "normal": s["normal"], "half_width": half_width, "lateral": lat, }
func query_ramp_height(sp_idx: int, lat: float) -> float:
	for r in ramps:
		if sp_idx >= r["idx_start"] and sp_idx <= r["idx_end"]:
			if abs(lat - float(r["lateral"])) <= float(r["width"]) * 0.55:
				var t: float = float(sp_idx - int(r["idx_start"])) / max(1.0, float(r["idx_end"] - r["idx_start"]))
				return sin(clampf(t, 0.0, 1.0) * PI * 0.65) * float(r["height"])
	return 0.0
func is_on_boost_pad(sp_idx: int, lat: float) -> bool:
	for bp in boost_pads:
		if sp_idx >= bp["idx_start"] and sp_idx <= bp["idx_end"]:
			if abs(lat - float(bp["lateral"])) <= float(bp["width"]) * 0.6:
				return true
	return false
func _setup_environment() -> void:
	world_env = WorldEnvironment.new()
	var env: = Environment.new()
	var sky: = Sky.new()
	var psky: = ProceduralSkyMaterial.new()
	psky.sky_top_color = track_def["sky_top"]
	psky.sky_horizon_color = track_def["sky_horizon"]
	psky.ground_horizon_color = track_def["sky_horizon"] * 0.88
	psky.ground_bottom_color = track_def["ambient_color"] * 0.72
	psky.sun_angle_max = 18.0
	sky.sky_material = psky
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = track_def["ambient_color"]
	env.ambient_light_energy = float(track_def["ambient_energy"])
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.86
	env.fog_enabled = true
	env.fog_light_color = track_def["fog_color"]
	env.fog_density = float(track_def["fog_density"]) * 0.72
	env.fog_sky_affect = 0.25
	if GameState.graphics_quality >= 1:
		env.glow_enabled = true
		env.glow_intensity = 0.42
		env.glow_bloom = 0.14
		env.glow_hdr_threshold = 1.05
	world_env.environment = env
	add_child(world_env)
	sun_light = DirectionalLight3D.new()
	sun_light.light_color = track_def["sun_color"]
	sun_light.light_energy = float(track_def["sun_energy"])
	sun_light.rotation_degrees = track_def["sun_angle"]
	sun_light.shadow_enabled = GameState.graphics_quality >= 1
	sun_light.directional_shadow_max_distance = 135.0
	add_child(sun_light)
	if track_def.get("has_aurora", false):
		var aur_mat: = ShaderMaterial.new()
		aur_mat.shader = load("res://assets/shaders/aurora.gdshader")
		for i in range(4):
			var plane: = MeshInstance3D.new()
			var pm: = PlaneMesh.new()
			pm.size = Vector2(360.0, 95.0)
			pm.subdivide_width = 16
			plane.mesh = pm
			plane.material_override = aur_mat
			plane.position = Vector3(-70 + i * 42, 62 + i * 8, -165 + i * 35)
			plane.rotation_degrees = Vector3(68, -18 + i * 22, 0)
			add_child(plane)
func _build_road_and_rails() -> void:
	var n: = samples.size()
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_bank: = SurfaceTool.new()
	st_bank.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v_acc: = 0.0
	for i in range(n):
		var j: = (i + 1) % n
		var s0: Dictionary = samples[i]
		var s1: Dictionary = samples[j]
		var p0: Vector3 = s0["pos"]
		var p1: Vector3 = s1["pos"]
		var r0: Vector3 = s0["right"]
		var r1: Vector3 = s1["right"]
		var n0: Vector3 = s0["normal"]
		var n1: Vector3 = s1["normal"]
		var seg_len: = p0.distance_to(p1)
		var v0: = v_acc / 16.0
		v_acc += seg_len
		var v1: = v_acc / 16.0
		var l0: = p0 - r0 * half_width
		var rr0: = p0 + r0 * half_width
		var l1: = p1 - r1 * half_width
		var rr1: = p1 + r1 * half_width
		st.set_normal(n0) ; st.set_uv(Vector2(0, v0)) ; st.add_vertex(l0)
		st.set_normal(n0) ; st.set_uv(Vector2(1, v0)) ; st.add_vertex(rr0)
		st.set_normal(n1) ; st.set_uv(Vector2(1, v1)) ; st.add_vertex(rr1)
		st.set_normal(n0) ; st.set_uv(Vector2(0, v0)) ; st.add_vertex(l0)
		st.set_normal(n1) ; st.set_uv(Vector2(1, v1)) ; st.add_vertex(rr1)
		st.set_normal(n1) ; st.set_uv(Vector2(0, v1)) ; st.add_vertex(l1)
		var b_out: = 7.5
		var b_drop: = -2.6
		var b_up: = 1.05
		for side in [-1.0, 1.0]:
			var inner0: Vector3 = p0 + r0 * (side * half_width)
			var inner1: Vector3 = p1 + r1 * (side * half_width)
			var mid0: Vector3 = p0 + r0 * (side * (half_width + 1.8)) + Vector3(0, b_up, 0)
			var mid1: Vector3 = p1 + r1 * (side * (half_width + 1.8)) + Vector3(0, b_up, 0)
			var out0: Vector3 = p0 + r0 * (side * (half_width + b_out)) + Vector3(0, b_drop, 0)
			var out1: Vector3 = p1 + r1 * (side * (half_width + b_out)) + Vector3(0, b_drop, 0)
			if side < 0:
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v0)) ; st_bank.add_vertex(inner0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(inner1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(inner1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v1)) ; st_bank.add_vertex(mid1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(out0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(mid1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(out0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(mid1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v1)) ; st_bank.add_vertex(out1)
			else:
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(inner0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(mid1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(inner0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(mid1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v1)) ; st_bank.add_vertex(inner1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v0)) ; st_bank.add_vertex(out0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(out1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v0)) ; st_bank.add_vertex(mid0)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(1, v1)) ; st_bank.add_vertex(out1)
				st_bank.set_normal(Vector3.UP) ; st_bank.set_uv(Vector2(0, v1)) ; st_bank.add_vertex(mid1)
	var road_mi: = MeshInstance3D.new()
	road_mi.mesh = st.commit()
	var road_key: String = str(track_def["road_tex"])
	var rmat: = StandardMaterial3D.new()
	rmat.albedo_color = Color(0.76, 0.86, 1.0) if road_key == "snow_track" else Color(0.86, 0.94, 1.0)
	rmat.albedo_texture = load("res://assets/textures/%s_albedo.png" % road_key)
	var n_path: = "res://assets/textures/%s_normal.png" % road_key
	if ResourceLoader.exists(n_path):
		rmat.normal_enabled = true
		rmat.normal_texture = load(n_path)
		rmat.normal_scale = 0.85
	var rough_path: = "res://assets/textures/%s_roughness.png" % road_key
	if ResourceLoader.exists(rough_path):
		rmat.roughness_texture = load(rough_path)
	else:
		rmat.roughness = 0.24 if road_key == "ice_lake" else 0.65
	rmat.metallic = 0.08 if road_key == "ice_lake" else 0.02
	road_mi.material_override = rmat
	add_child(road_mi)
	var bank_mi: = MeshInstance3D.new()
	bank_mi.mesh = st_bank.commit()
	var bmat: = StandardMaterial3D.new()
	bmat.albedo_color = Color(0.78, 0.86, 0.96)
	bmat.albedo_texture = load("res://assets/textures/snow_ground_albedo.png")
	bmat.normal_enabled = true
	bmat.normal_texture = load("res://assets/textures/snow_ground_normal.png")
	bmat.normal_scale = 0.7
	bmat.roughness = 0.78
	bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bank_mi.material_override = bmat
	add_child(bank_mi)
	var fence_step: = 6
	for i in range(0, n, fence_step):
		var s0: Dictionary = samples[i]
		var p0: Vector3 = s0["pos"]
		var r0: Vector3 = s0["right"]
		var t_prev: Vector3 = samples[(i - 4 + n) % n]["tangent"]
		var t_next: Vector3 = samples[(i + 4) % n]["tangent"]
		var cross_y: = t_prev.cross(t_next).y
		if abs(cross_y) > 0.26:
			var outer_side: = -1.0 if cross_y > 0.0 else 1.0
			var chev: = ModelBuilder.build_chevron_sign()
			chev.position = p0 + r0 * (outer_side * (half_width + 4.8)) + Vector3(0, 0.2, 0)
			chev.look_at_from_position(chev.position, p0 - s0["tangent"] * 6.0, Vector3.UP)
			add_child(chev)
func _build_terrain_and_mountains() -> void:
	var min_y: = 0.0
	for s in samples:
		min_y = min(min_y, s["pos"].y)
	var ground: = MeshInstance3D.new()
	var pm: = PlaneMesh.new()
	pm.size = Vector2(1400, 1400)
	ground.mesh = pm
	ground.position = Vector3(-75, min_y - 3.6, -75)
	var gmat: = StandardMaterial3D.new()
	if track_def["biome"] == "ice_lake":
		gmat.albedo_texture = load("res://assets/textures/ice_lake_albedo.png")
		gmat.normal_enabled = true
		gmat.normal_texture = load("res://assets/textures/ice_lake_normal.png")
		gmat.roughness = 0.18
		gmat.metallic = 0.12
		gmat.uv1_scale = Vector3(24, 24, 1)
	else:
		gmat.albedo_texture = load("res://assets/textures/snow_ground_albedo.png")
		gmat.normal_enabled = true
		gmat.normal_texture = load("res://assets/textures/snow_ground_normal.png")
		gmat.roughness = 0.84
		gmat.uv1_scale = Vector3(36, 36, 1)
	ground.material_override = gmat
	add_child(ground)
	var mat_rock: = ModelBuilder.make_std_mat(Color(0.46, 0.54, 0.66), 0.94, 0.0, "res://assets/textures/rock_cliff_albedo.png")
	var mat_peak_snow: = ModelBuilder.make_std_mat(Color(0.78, 0.86, 0.96), 0.8, 0.0)
	var center: = Vector3(-75, min_y - 4.0, -75)
	var count: = 28
	for i in range(count):
		var ang: = i * TAU / float(count) + sin(i * 2.3) * 0.08
		var dist: = 330.0 + fmod(float(i * 47), 110.0)
		var mh: = 95.0 + fmod(float(i * 61), 130.0)
		var mr: = 62.0 + fmod(float(i * 29), 44.0)
		var mpos: = center + Vector3(cos(ang) * dist, mh * 0.42, sin(ang) * dist)
		var peak: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = 4.0
		cm.bottom_radius = mr
		cm.height = mh
		cm.radial_segments = 7
		peak.mesh = cm
		peak.material_override = mat_rock
		peak.position = mpos
		peak.rotation_degrees = Vector3(0, i * 37, 0)
		add_child(peak)
		var cap: = MeshInstance3D.new()
		var capm: = CylinderMesh.new()
		capm.top_radius = 3.5
		capm.bottom_radius = mr * 0.46
		capm.height = mh * 0.42
		capm.radial_segments = 7
		cap.mesh = capm
		cap.material_override = mat_peak_snow
		cap.position = mpos + Vector3(0, mh * 0.32, 0)
		cap.rotation_degrees = Vector3(0, i * 37, 0)
		add_child(cap)
	var cit: = ModelBuilder.build_sun_citadel(1.1, track_def["beam_color"])
	cit.position = track_def["citadel_pos"]
	add_child(cit)
func _build_features() -> void:
	var n: = samples.size()
	var fin_idx: = 10
	var fs: Dictionary = samples[fin_idx]
	var fin: = ModelBuilder.build_finish_gantry(half_width * 2.0)
	fin.position = fs["pos"]
	fin.look_at_from_position(fin.position, fs["pos"] - fs["tangent"] * 6.0, Vector3.UP)
	add_child(fin)
	var start_strip: = MeshInstance3D.new()
	var sbm: = BoxMesh.new()
	sbm.size = Vector3(half_width * 1.92, 0.04, 1.8)
	start_strip.mesh = sbm
	start_strip.material_override = ModelBuilder.make_std_mat(Color.WHITE, 0.5, 0.0, "res://assets/textures/finish_banner.png")
	start_strip.position = fs["pos"] + Vector3(0, 0.03, 0)
	start_strip.look_at_from_position(start_strip.position, fs["pos"] - fs["tangent"] * 6.0, Vector3.UP)
	add_child(start_strip)
	for bi in [5, 16, int(n * 0.35), int(n * 0.68)]:
		var bs: Dictionary = samples[bi % n]
		for side in [-1.0, 1.0]:
			var banner: = ModelBuilder.build_banner_pole(side > 0 and track_index % 2 == 1)
			banner.position = bs["pos"] + bs["right"] * (side * (half_width + 2.2))
			banner.look_at_from_position(banner.position, banner.position - bs["tangent"] * 10.0, Vector3.UP)
			add_child(banner)
	var mat_ramp: = ModelBuilder.make_std_mat(Color(0.24, 0.72, 1.0), 0.32, 0.1, "res://assets/textures/boost_pad.png", Color(0.18, 0.68, 1.0), 0.9)
	for rf in track_def["ramp_fracs"]:
		var r_idx: = int(float(n) * float(rf))
		var rs: Dictionary = samples[r_idx % n]
		ramps.append({ "idx_start": r_idx, "idx_end": (r_idx + 4) % n, "lateral": 0.0, "width": 7.5, "height": 2.4 })
		var ramp_mesh: = MeshInstance3D.new()
		var rm: = BoxMesh.new()
		rm.size = Vector3(7.2, 0.55, 8.8)
		ramp_mesh.mesh = rm
		ramp_mesh.material_override = mat_ramp
		ramp_mesh.position = rs["pos"] + rs["tangent"] * 4.0 + Vector3(0, 0.85, 0)
		ramp_mesh.look_at_from_position(ramp_mesh.position, rs["pos"] + rs["tangent"] * 12.0 + Vector3(0, 2.2, 0), Vector3.UP)
		add_child(ramp_mesh)
	var mat_boost: = ModelBuilder.make_std_mat(Color.WHITE, 0.2, 0.1, "res://assets/textures/boost_pad.png", Color(0.2, 0.9, 1.0), 1.6)
	for bf in track_def["boost_fracs"]:
		var b_idx: = int(float(n) * float(bf))
		var bs: Dictionary = samples[b_idx % n]
		var lat: = 0.0 if int(bf * 100) % 2 == 0 else(-2.6 if b_idx % 2 == 0 else 2.6)
		boost_pads.append({ "idx_start": b_idx, "idx_end": (b_idx + 3) % n, "lateral": lat, "width": 4.4 })
		var pad: = MeshInstance3D.new()
		var pm: = BoxMesh.new()
		pm.size = Vector3(4.2, 0.08, 7.2)
		pad.mesh = pm
		pad.material_override = mat_boost
		pad.position = bs["pos"] + bs["right"] * lat + Vector3(0, 0.05, 0)
		pad.look_at_from_position(pad.position, bs["pos"] + bs["right"] * lat + bs["tangent"] * 8.0 + Vector3(0, 0.05, 0), Vector3.UP)
		add_child(pad)
	for tr in track_def["tunnel_ranges"]:
		var i0: = int(float(n) * float(tr[0]))
		var i1: = int(float(n) * float(tr[1]))
		var is_gold: bool = str(track_def["biome"]) == "last_sun"
		var mat_arch: = ModelBuilder.make_std_mat(Color(0.95, 0.72, 0.18) if is_gold else Color(0.28, 0.74, 0.98, 0.88), 0.18, 0.35 if is_gold else 0.1, "", Color(1.0, 0.76, 0.22) if is_gold else Color(0.2, 0.76, 1.0), 1.2 if is_gold else 0.85)
		for ti in range(i0, i1 + 1, 2):
			var ts: Dictionary = samples[ti % n]
			var arch: = Node3D.new()
			arch.position = ts["pos"]
			arch.look_at_from_position(arch.position, ts["pos"] + ts["tangent"] * 6.0, Vector3.UP)
			var tm: = TorusMesh.new()
			tm.inner_radius = half_width + 0.8
			tm.outer_radius = half_width + 2.6
			tm.rings = 16
			tm.ring_segments = 8
			var ami: = MeshInstance3D.new()
			ami.mesh = tm
			ami.material_override = mat_arch
			ami.rotation_degrees = Vector3(90, 0, 0)
			arch.add_child(ami)
			add_child(arch)
	var mat_haz: = ModelBuilder.make_std_mat(Color(0.88, 0.16, 0.22) if track_def["biome"] == "christmas" else Color(0.54, 0.74, 0.96), 0.32, 0.1, "", Color(1.0, 0.22, 0.22) if track_def["biome"] == "christmas" else Color(0.2, 0.65, 1.0), 0.45)
	for hf in track_def["hazard_fracs"]:
		var h_idx: = int(float(n) * float(hf))
		var hs: Dictionary = samples[h_idx % n]
		var h_lat: float = 3.2 if h_idx % 2 == 0 else -3.2
		var hz: = Node3D.new()
		hz.position = hs["pos"] + hs["right"] * h_lat + Vector3(0, 1.05, 0)
		var hmi: = MeshInstance3D.new()
		var sm: PrimitiveMesh
		if str(track_def["biome"]) == "christmas":
			var b: = BoxMesh.new()
			b.size = Vector3(2.1, 2.1, 2.1)
			sm = b
		else:
			var sp: = SphereMesh.new()
			sp.radius = 1.15
			sp.height = 2.3
			sm = sp
		hmi.mesh = sm
		hmi.material_override = mat_haz
		hz.add_child(hmi)
		add_child(hz)
		hazards.append(hz)
func _build_biome_props() -> void:
	var n: = samples.size()
	var biome: String = str(track_def["biome"])
	var holiday: = (biome == "christmas")
	var s_hero: Dictionary = samples[5]
	if biome == "village" or biome == "christmas":
		var sman: = ModelBuilder.build_snowman(1.35)
		sman.position = s_hero["pos"] - s_hero["right"] * (half_width + 3.2)
		sman.look_at_from_position(sman.position, s_hero["pos"] + Vector3(0, 2.0, 10.0), Vector3.UP)
		add_child(sman)
		var lodge: = ModelBuilder.build_alpine_chalet(2, 1.05)
		lodge.position = s_hero["pos"] - s_hero["right"] * (half_width + 13.5) - s_hero["tangent"] * 6.0
		lodge.look_at_from_position(lodge.position, s_hero["pos"], Vector3.UP)
		add_child(lodge)
		var tower: = ModelBuilder.build_watchtower()
		tower.position = s_hero["pos"] + s_hero["right"] * (half_width + 13.5) + s_hero["tangent"] * 12.0
		add_child(tower)
	var mat_canyon: = ModelBuilder.make_std_mat(Color(0.56, 0.44, 0.36), 0.92, 0.0, "res://assets/textures/rock_cliff_albedo.png")
	var mat_flare: = ModelBuilder.make_std_mat(Color(1.0, 0.34, 0.12), 0.2, 0.0, "", Color(1.0, 0.32, 0.08), 3.6)
	var tree_step: = 4 if biome == "forest" else 5
	for i in range(0, n, tree_step):
		var s: Dictionary = samples[i]
		for side in [-1.0, 1.0]:
			var off: = half_width + 11.5 + fmod(float(i * 19 + (7 if side > 0 else 3)), 10.0)
			var pos: Vector3 = s["pos"] + s["right"] * (side * off)
			if biome == "canyon":
				var pillar: = MeshInstance3D.new()
				var cm: = CylinderMesh.new()
				cm.top_radius = 6.0
				cm.bottom_radius = 10.5
				cm.height = 36.0 + fmod(float(i * 13), 24.0)
				cm.radial_segments = 7
				pillar.mesh = cm
				pillar.material_override = mat_canyon
				pillar.position = pos + s["right"] * (side * 8.5) + Vector3(0, 14.0, 0)
				add_child(pillar)
			elif biome == "storm":
				if i % 10 == 0:
					var fl: = MeshInstance3D.new()
					var fm: = SphereMesh.new()
					fm.radius = 0.42
					fm.height = 0.84
					fl.mesh = fm
					fl.material_override = mat_flare
					fl.position = s["pos"] + s["right"] * (side * (half_width + 1.4)) + Vector3(0, 1.8, 0)
					add_child(fl)
				if i % 15 == 0:
					var tp: = ModelBuilder.build_pine_tree(0.9 + fmod(float(i), 5) * 0.15, false)
					tp.position = pos
					add_child(tp)
			elif biome == "glacier" or biome == "aurora":
				var cry: = ModelBuilder.build_crystal_mesh()
				cry.scale = Vector3.ONE * (1.8 + fmod(float(i), 3) * 0.6)
				cry.position = pos + Vector3(0, 2.2, 0)
				add_child(cry)
				if i % 10 == 0:
					var tp: = ModelBuilder.build_pine_tree(1.0 + fmod(float(i), 4) * 0.2, false)
					tp.position = pos + s["right"] * (side * 6.0)
					add_child(tp)
			else:
				if i % 15 == 0 and (biome == "village" or biome == "christmas"):
					var ch: = ModelBuilder.build_alpine_chalet(1 + (i % 2), 0.92)
					ch.position = pos + s["right"] * (side * 6.5)
					ch.look_at_from_position(ch.position, s["pos"], Vector3.UP)
					add_child(ch)
				else:
					var tp: = ModelBuilder.build_pine_tree(0.95 + fmod(float(i * 7), 10) * 0.08, holiday)
					tp.position = pos
					add_child(tp)
				if i % 20 == 0 and (biome == "village" or biome == "christmas" or biome == "ice_lake"):
					var sm: = ModelBuilder.build_snowman(0.95)
					sm.position = s["pos"] + s["right"] * (side * (half_width + 3.8))
					add_child(sm)
func _build_checkpoints() -> void:
	checkpoints.clear()
	var n: = samples.size()
	var cp_count: = 8
	for c in range(cp_count):
		var sp_i: = int(float(c) * float(n) / float(cp_count))
		var s: Dictionary = samples[sp_i]
		var cp: = Checkpoint.new()
		cp.setup(c, sp_i, s["pos"], s["tangent"])
		add_child(cp)
		checkpoints.append(cp)
func spawn_collectibles(racers: Array) -> void:
	for child in collectibles_parent.get_children():
		child.queue_free()
	var n: = samples.size()
	var hero_line: = [{ "idx": 4, "lat": -2.6, "kind": Collectible.Kind.COIN }, { "idx": 6, "lat": -1.4, "kind": Collectible.Kind.CRYSTAL }, { "idx": 8, "lat": -0.4, "kind": Collectible.Kind.CRYSTAL }, { "idx": 9, "lat": 2.4, "kind": Collectible.Kind.COIN },]
	for hl in hero_line:
		var hs: Dictionary = samples[int(hl["idx"]) % n]
		var c: = Collectible.new()
		c.setup(hl["kind"], hs["pos"] + hs["right"] * float(hl["lat"]) + Vector3(0, 1.15, 0), racers)
		collectibles_parent.add_child(c)
	for i in range(14, n - 4, 4):
		var s: Dictionary = samples[i]
		var wave_lat: = sin(float(i) * 0.24) * (half_width * 0.45)
		var is_cry: = (i % 20 == 0)
		var col_item: = Collectible.new()
		col_item.setup(Collectible.Kind.CRYSTAL if is_cry else Collectible.Kind.COIN, s["pos"] + s["right"] * wave_lat + Vector3(0, 1.15, 0), racers)
		collectibles_parent.add_child(col_item)
func check_hazard_collisions(racers: Array) -> void:
	for hz in hazards:
		if hz == null or not is_instance_valid(hz):
			continue
		for r in racers:
			if r == null or not is_instance_valid(r):
				continue
			if r.global_position.distance_squared_to(hz.global_position) <= 4.4:
				r.apply_hazard_hit()
func _build_ambient_weather() -> void:
	snow_particles = CPUParticles3D.new()
	var amount: = int(track_def["snow_amount"])
	if GameState.graphics_quality == 0:
		amount = int(amount * 0.45)
	snow_particles.amount = amount
	snow_particles.lifetime = 3.2
	snow_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow_particles.emission_box_extents = Vector3(45.0, 22.0, 45.0)
	snow_particles.gravity = Vector3(-4.0 if track_def["biome"] == "storm" else -0.8, -5.5, -2.5 if track_def["biome"] == "storm" else 0.0)
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.32, 0.32)
	snow_particles.mesh = qm
	var sm: = StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sm.albedo_color = Color(1, 1, 1, 0.85)
	if ResourceLoader.exists("res://assets/textures/snowflake.png"):
		sm.albedo_texture = load("res://assets/textures/snowflake.png")
	snow_particles.material_override = sm
	snow_particles.emitting = true
	add_child(snow_particles)
func update_weather_follow(target_pos: Vector3) -> void:
	if snow_particles != null:
		snow_particles.global_position = target_pos + Vector3(0, 14.0, 0)
