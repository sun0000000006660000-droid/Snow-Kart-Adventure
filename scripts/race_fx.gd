extends Node

const GRADE_SHADER: String = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	c += vec3(-0.035, 0.012, 0.035) * (1.0 - smoothstep(0.1, 0.6, luma));
	c += vec3(0.035, 0.012, -0.03) * smoothstep(0.5, 0.95, luma);
	float d = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - 0.28 * smoothstep(0.38, 0.78, d);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""

func _ready() -> void:
	await get_tree().process_frame
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	var track: Node = _find(scene, "track")
	var kart: Node = _find(scene, "kart")
	if track != null:
		_build_ruins(track)
		_warm_colours(track)
		_build_crates(track)
		_build_terrain(track)
		_place_models(track, "res://assets/models/house.glb", 3, 10.0, 24.0, 16.0)
		_place_models(track, "res://assets/models/gems.glb", 8, 2.6, 5.0, 2.0)
	if kart != null:
		_build_headlights(kart)
	if GameState.graphics_quality >= 1:
		_build_grade()

func _find(node: Node, kind: String) -> Node:
	if kind == "track" and node is TrackBuilder:
		return node
	if kind == "kart" and node is KartPhysics and node.is_player:
		return node
	for child in node.get_children():
		var found: Node = _find(child, kind)
		if found != null:
			return found
	return null

func _build_grade() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = -1
	var rect: ColorRect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shader: Shader = Shader.new()
	shader.code = GRADE_SHADER
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	rect.material = mat
	layer.add_child(rect)
	add_child(layer)

func _build_ruins(track: Node) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2026
	var parts: Array = []
	var count: int = int(track.get_point_count())
	var half_w: float = float(track.get_half_width())
	var step: int = 14 if GameState.graphics_quality >= 1 else 28
	for i in range(8, count, step):
		var s: Dictionary = track.get_sample(i)
		var pos: Vector3 = s["pos"]
		var right: Vector3 = s["right"]
		var side: float = 1.0 if rng.randf() > 0.5 else -1.0
		var origin: Vector3 = pos + right * side * (half_w + rng.randf_range(12.0, 22.0))
		if not _is_clear(track, origin, half_w + 8.0):
			continue
		var size: float = rng.randf_range(0.7, 1.5)
		var turn: Basis = Basis(Vector3.UP, rng.randf() * TAU)
		var broken: float = rng.randf_range(0.45, 1.0)
		parts.append(_block(origin, turn, Vector3(-2.6, 3.0, 0.0) * size, Vector3(1.3, 9.0, 1.3) * size, 0.0))
		parts.append(_block(origin, turn, Vector3(2.6, 3.0 * broken - 1.5 * (1.0 - broken), 0.0) * size, Vector3(1.3, 9.0 * broken, 1.3) * size, rng.randf_range(-0.12, 0.12)))
		if broken > 0.75:
			parts.append(_block(origin, turn, Vector3(0.0, 7.9, 0.0) * size, Vector3(7.2, 1.2, 1.6) * size, rng.randf_range(-0.07, 0.07)))
	var mesh: BoxMesh = BoxMesh.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.86, 1.0)
	mat.roughness = 0.6
	mat.rim_enabled = true
	if ResourceLoader.exists("res://assets/retro/stone.png"):
		mat.albedo_texture = load("res://assets/retro/stone.png")
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.4, 0.4, 0.4)
	mesh.material = mat
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = parts.size()
	for n in range(parts.size()):
		multi.set_instance_transform(n, parts[n])
	var inst: MultiMeshInstance3D = MultiMeshInstance3D.new()
	inst.multimesh = multi
	track.add_child(inst)

func _is_clear(track: Node, point: Vector3, gap: float) -> bool:
	for i in range(0, int(track.get_point_count()), 3):
		var s: Dictionary = track.get_sample(i)
		var pos: Vector3 = s["pos"]
		if Vector2(point.x - pos.x, point.z - pos.z).length() < gap:
			return false
	return true

func _block(origin: Vector3, turn: Basis, offset: Vector3, size: Vector3, lean: float) -> Transform3D:
	var shape: Basis = turn * Basis(Vector3.FORWARD, lean) * Basis.from_scale(size)
	return Transform3D(shape, origin + turn * offset)

func _build_headlights(kart: Node) -> void:
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.08
	cone.bottom_radius = 1.1
	cone.height = 7.0
	cone.cap_top = false
	cone.cap_bottom = false
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(1.0, 0.85, 0.55, 0.05)
	for x in [-0.55, 0.55]:
		var beam: MeshInstance3D = MeshInstance3D.new()
		beam.mesh = cone
		beam.material_override = mat
		beam.rotation_degrees = Vector3(84.0, 0.0, 0.0)
		beam.position = Vector3(x, 0.4, -4.8)
		kart.add_child(beam)
	var lamp: SpotLight3D = SpotLight3D.new()
	lamp.position = Vector3(0.0, 1.0, -1.4)
	lamp.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	lamp.light_color = Color(1.0, 0.85, 0.6)
	lamp.light_energy = 2.0
	lamp.spot_range = 22.0
	lamp.spot_angle = 32.0
	kart.add_child(lamp)

func _warm_colours(track: Node) -> void:
	var world: WorldEnvironment = track.world_env
	if world != null and world.environment != null:
		var env: Environment = world.environment
		env.adjustment_enabled = true
		env.adjustment_saturation = 1.22
		env.adjustment_contrast = 1.08
		env.ambient_light_color = env.ambient_light_color.lerp(Color(0.55, 0.68, 1.0), 0.25)
	var sun: DirectionalLight3D = track.sun_light
	if sun != null:
		sun.light_color = sun.light_color.lerp(Color(1.0, 0.82, 0.58), 0.45)

func _place_models(track: Node, path: String, wanted: int, height: float, offset: float, radius: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var scene: PackedScene = load(path)
	if scene == null:
		return
	if GameState.graphics_quality == 0:
		wanted = int(wanted / 2)
	var count: int = int(track.get_point_count())
	var half_w: float = float(track.get_half_width())
	var placed: int = 0
	for n in range(wanted * 4):
		if placed >= wanted:
			return
		var i: int = int(float(n) / float(wanted * 4) * count) + 5
		var s: Dictionary = track.get_sample(i)
		var pos: Vector3 = s["pos"]
		var right: Vector3 = s["right"]
		var side: float = 1.0 if n % 2 == 0 else -1.0
		var spot: Vector3 = pos + right * side * (half_w + offset)
		if not _is_clear(track, spot, half_w + radius):
			continue
		var model: Node3D = scene.instantiate()
		_strip(model)
		var box: AABB = _bounds(model, Transform3D.IDENTITY)
		if box.size.y <= 0.001:
			model.free()
			return
		var k: float = height / box.size.y
		if radius > 8.0:
			k = min(k, 24.0 / max(box.size.x, box.size.z))
		var holder: Node3D = Node3D.new()
		var centre: Vector3 = box.get_center()
		model.scale = Vector3.ONE * k
		model.position = Vector3(-centre.x, -box.position.y, -centre.z) * k
		holder.add_child(model)
		holder.position = spot
		holder.rotation.y = atan2(pos.x - spot.x, pos.z - spot.z)
		track.add_child(holder)
		placed += 1

func _strip(node: Node) -> void:
	for child in node.get_children():
		if child is Camera3D or child is Light3D:
			node.remove_child(child)
			child.free()
		else:
			_strip(child)

func _bounds(node: Node, xform: Transform3D) -> AABB:
	var total: AABB = AABB()
	if node is MeshInstance3D:
		total = xform * node.get_aabb()
		node.visibility_range_end = 220.0
	for child in node.get_children():
		var next: Transform3D = xform
		if child is Node3D:
			next = xform * child.transform
		var box: AABB = _bounds(child, next)
		if box.size != Vector3.ZERO:
			total = box if total.size == Vector3.ZERO else total.merge(box)
	return total

func _build_terrain(track: Node) -> void:
	if not ClassDB.class_exists("Terrain3D") or GameState.graphics_quality == 0:
		return
	var points: Array = []
	var low: Vector3 = Vector3(INF, INF, INF)
	var high: Vector3 = Vector3(-INF, -INF, -INF)
	for i in range(0, int(track.get_point_count()), 6):
		var p: Vector3 = track.get_sample(i)["pos"]
		points.append(p)
		low = low.min(p)
		high = high.max(p)
	if points.is_empty():
		return
	const SIZE: int = 256
	var extent: float = max(high.x - low.x, high.z - low.z) + 500.0
	var spacing: float = extent / float(SIZE)
	var start: Vector3 = Vector3((low.x + high.x) * 0.5 - extent * 0.5, 0.0, (low.z + high.z) * 0.5 - extent * 0.5)
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = 2026
	noise.frequency = 0.006
	noise.fractal_octaves = 4
	var heights: Image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RF)
	var near: float = float(track.get_half_width()) + 45.0
	for z in range(SIZE):
		for x in range(SIZE):
			var wx: float = start.x + x * spacing
			var wz: float = start.z + z * spacing
			var best: float = INF
			for p in points:
				var d: float = (p.x - wx) * (p.x - wx) + (p.z - wz) * (p.z - wz)
				if d < best:
					best = d
			var rise: float = smoothstep(near, near + 120.0, sqrt(best))
			var peak: float = 25.0 + max(0.0, noise.get_noise_2d(wx, wz) + 0.35) * 90.0
			heights.set_pixel(x, z, Color(low.y - 8.0 + rise * peak, 0.0, 0.0))
	var terrain: Node = ClassDB.instantiate("Terrain3D")
	terrain.set("vertex_spacing", spacing)
	terrain.set("collision_mode", 0)
	track.add_child(terrain)
	var assets: Object = terrain.get("assets")
	if assets != null and ResourceLoader.exists("res://assets/textures/snow_ground_albedo.png"):
		var snow: Object = ClassDB.instantiate("Terrain3DTextureAsset")
		var image: Image = load("res://assets/textures/snow_ground_albedo.png").get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		image.resize(512, 512)
		image.generate_mipmaps()
		snow.set("albedo_texture", ImageTexture.create_from_image(image))
		assets.call("set_texture_asset", 0, snow)
	var data: Object = terrain.get("data")
	if data != null:
		data.call("import_images", [heights, null, null], start, 0.0, 1.0)

func _build_crates(track: Node) -> void:
	var count: int = int(track.get_point_count())
	var half_w: float = float(track.get_half_width())
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3.ONE * 0.9
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.55, 0.3)
	if ResourceLoader.exists("res://assets/textures/wood_planks_albedo.png"):
		mat.albedo_texture = load("res://assets/textures/wood_planks_albedo.png")
	box.material = mat
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = box.size
	var stacks: int = 8 if GameState.graphics_quality >= 1 else 4
	for n in range(stacks):
		var s: Dictionary = track.get_sample(int(float(n + 1) / float(stacks + 1) * count))
		var pos: Vector3 = s["pos"]
		var right: Vector3 = s["right"]
		var side: float = 1.0 if n % 2 == 0 else -1.0
		var base: Vector3 = pos + right * side * half_w * 0.6
		var holder: Node3D = Node3D.new()
		holder.position = base
		track.add_child(holder)
		var ground: StaticBody3D = StaticBody3D.new()
		ground.collision_layer = 8
		ground.collision_mask = 0
		var ground_shape: CollisionShape3D = CollisionShape3D.new()
		var slab: BoxShape3D = BoxShape3D.new()
		slab.size = Vector3(30.0, 1.0, 30.0)
		ground_shape.shape = slab
		ground_shape.position.y = -0.5
		ground.add_child(ground_shape)
		holder.add_child(ground)
		var crates: Array = []
		for offset in [Vector3(-0.5, 0.46, 0.0), Vector3(0.5, 0.46, 0.0), Vector3(0.0, 1.38, 0.0)]:
			var body: RigidBody3D = RigidBody3D.new()
			body.mass = 4.0
			body.collision_layer = 8
			body.collision_mask = 8
			body.freeze = true
			body.position = offset
			var view: MeshInstance3D = MeshInstance3D.new()
			view.mesh = box
			body.add_child(view)
			var solid: CollisionShape3D = CollisionShape3D.new()
			solid.shape = shape
			body.add_child(solid)
			holder.add_child(body)
			crates.append(body)
		var trigger: Area3D = Area3D.new()
		trigger.collision_layer = 0
		trigger.collision_mask = 2
		var trigger_shape: CollisionShape3D = CollisionShape3D.new()
		var ball: SphereShape3D = SphereShape3D.new()
		ball.radius = 1.6
		trigger_shape.shape = ball
		trigger_shape.position.y = 0.8
		trigger.add_child(trigger_shape)
		trigger.body_entered.connect(_knock.bind(crates, holder))
		holder.add_child(trigger)

func _knock(kart: Node, crates: Array, holder: Node3D) -> void:
	if not (kart is KartPhysics) or not holder.visible or holder.has_meta("hit"):
		return
	holder.set_meta("hit", true)
	var push: Vector3 = kart.velocity * 0.35 + Vector3(0.0, 5.0, 0.0)
	for body in crates:
		body.set_deferred("freeze", false)
		var spread: Vector3 = Vector3(randf_range(-2.0, 2.0), randf_range(0.0, 2.0), randf_range(-2.0, 2.0))
		body.call_deferred("apply_central_impulse", (push + spread) * body.mass)
	if kart.is_player:
		AudioManager.play_sfx("collision")
	get_tree().create_timer(4.0).timeout.connect(holder.hide)
