class_name SnowFX
extends Node3D
var spray_left: CPUParticles3D
var spray_right: CPUParticles3D
var drift_sparks: CPUParticles3D
var fx_color: Color = Color(0.92, 0.96, 1.0)
var track_timer: float = 0.0
var track_parent: Node3D
var track_marks: Array = []
const MAX_TRACK_MARKS: = 90
static var _mark_mesh: BoxMesh
static var _mark_mat: StandardMaterial3D
func setup(custom_fx_color: Color, marks_container: Node3D = null) -> void:
	fx_color = custom_fx_color
	track_parent = marks_container
	var tex_sf: Texture2D = load("res://assets/textures/snowflake.png") if ResourceLoader.exists("res://assets/textures/snowflake.png") else null
	spray_left = _make_spray(Vector3(-0.92, 0.2, 0.95), tex_sf)
	spray_right = _make_spray(Vector3(0.92, 0.2, 0.95), tex_sf)
	add_child(spray_left)
	add_child(spray_right)
	drift_sparks = CPUParticles3D.new()
	drift_sparks.position = Vector3(0.0, 0.26, 1.15)
	drift_sparks.amount = 24
	drift_sparks.lifetime = 0.32
	drift_sparks.emitting = false
	drift_sparks.local_coords = false
	var sm: = BoxMesh.new()
	sm.size = Vector3(0.11, 0.11, 0.22)
	drift_sparks.mesh = sm
	var smat: = StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.albedo_color = Color(1.0, 0.72, 0.16)
	smat.emission_enabled = true
	smat.emission = Color(1.0, 0.65, 0.12)
	smat.emission_energy_multiplier = 2.5
	drift_sparks.material_override = smat
	drift_sparks.direction = Vector3(0, 0.4, 1.0)
	drift_sparks.spread = 38.0
	drift_sparks.initial_velocity_min = 4.0
	drift_sparks.initial_velocity_max = 9.0
	drift_sparks.gravity = Vector3(0, -10.0, 0)
	add_child(drift_sparks)
	if _mark_mesh == null:
		_mark_mesh = BoxMesh.new()
		_mark_mesh.size = Vector3(0.42, 0.03, 0.95)
	if _mark_mat == null:
		_mark_mat = StandardMaterial3D.new()
		_mark_mat.albedo_color = Color(0.4, 0.56, 0.8, 0.48)
		_mark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mark_mat.roughness = 0.35
func _make_spray(pos: Vector3, tex: Texture2D) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	p.position = pos
	p.amount = 22
	p.lifetime = 0.45
	p.emitting = false
	p.local_coords = false
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.55, 0.55)
	p.mesh = qm
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(fx_color.r, fx_color.g, fx_color.b, 0.78)
	if tex != null:
		m.albedo_texture = tex
	p.material_override = m
	p.direction = Vector3(0, 0.45, 1.0)
	p.spread = 34.0
	p.initial_velocity_min = 3.5
	p.initial_velocity_max = 8.5
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.65
	p.scale_amount_max = 1.65
	return p
func update_fx(delta: float, grounded: bool, speed: float, is_drifting: bool, drift_tier: int, is_boosting: bool, world_xform: Transform3D) -> void:
	var spray_on: = grounded and speed > 5.0
	spray_left.emitting = spray_on
	spray_right.emitting = spray_on
	if is_boosting:
		spray_left.initial_velocity_max = 13.0
		spray_right.initial_velocity_max = 13.0
	else:
		spray_left.initial_velocity_max = 8.5
		spray_right.initial_velocity_max = 8.5
	drift_sparks.emitting = grounded and (is_drifting or is_boosting)
	if drift_sparks.emitting:
		var smat: StandardMaterial3D = drift_sparks.material_override
		if is_boosting:
			smat.albedo_color = Color(0.24, 0.9, 1.0)
			smat.emission = Color(0.24, 0.9, 1.0)
		elif drift_tier >= 2:
			smat.albedo_color = Color(0.95, 0.25, 1.0)
			smat.emission = Color(0.95, 0.25, 1.0)
		elif drift_tier == 1:
			smat.albedo_color = Color(0.25, 0.85, 1.0)
			smat.emission = Color(0.25, 0.85, 1.0)
		else:
			smat.albedo_color = Color(1.0, 0.72, 0.16)
			smat.emission = Color(1.0, 0.65, 0.12)
	if track_parent != null and grounded and speed > 4.0 and GameState.graphics_quality > 0:
		track_timer -= delta
		if track_timer <= 0.0:
			track_timer = 0.08 if is_drifting else 0.14
			for sx in [-0.92, 0.92]:
				var mark: = MeshInstance3D.new()
				mark.mesh = _mark_mesh
				mark.material_override = _mark_mat
				var pos: = world_xform * Vector3(sx, 0.04, 0.82)
				mark.global_transform = Transform3D(world_xform.basis, pos)
				track_parent.add_child(mark)
				track_marks.append(mark)
			while track_marks.size() > MAX_TRACK_MARKS:
				var old: Node = track_marks.pop_front()
				if is_instance_valid(old):
					old.queue_free()
