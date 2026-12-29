class_name Collectible
extends Node3D
enum Kind { COIN, CRYSTAL }
var kind: Kind = Kind.COIN
var value: int = 1
var collected: bool = false
var _base_y: float = 0.0
var _phase: float = 0.0
var _racers: Array = []
func setup(k: Kind, pos: Vector3, racers_ref: Array) -> void:
	kind = k
	value = 1
	position = pos
	_base_y = pos.y
	_phase = randf() * TAU
	_racers = racers_ref
	var mesh_node: = ModelBuilder.build_coin_mesh() if kind == Kind.COIN else ModelBuilder.build_crystal_mesh()
	add_child(mesh_node)
func _process(delta: float) -> void:
	if collected:
		return
	_phase += delta * 2.8
	rotation.y += delta * (2.6 if kind == Kind.COIN else 1.8)
	position.y = _base_y + sin(_phase) * 0.28
	var pickup_dist_sq: = 7.2 if kind == Kind.COIN else 8.0
	for r in _racers:
		if r == null or not is_instance_valid(r):
			continue
		if r.global_position.distance_squared_to(global_position) <= pickup_dist_sq:
			collected = true
			if kind == Kind.COIN:
				r.add_coin(value)
			else:
				r.add_crystal(value)
			var tw: = create_tween()
			tw.tween_property(self, "scale", Vector3.ONE * 1.65, 0.1)
			tw.tween_property(self, "scale", Vector3.ZERO, 0.12)
			tw.tween_callback(queue_free)
			return
