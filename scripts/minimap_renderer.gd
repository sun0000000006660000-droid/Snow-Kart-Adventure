class_name MinimapRenderer
extends Control
var track_points: PackedVector2Array = PackedVector2Array()
var racers: Array = []
var _bounds_min: Vector2 = Vector2.ZERO
var _bounds_max: Vector2 = Vector2(1, 1)
func setup(points: PackedVector2Array, racers_list: Array) -> void:
	track_points = points
	racers = racers_list
	if points.size() > 0:
		_bounds_min = points[0]
		_bounds_max = points[0]
		for p in points:
			_bounds_min.x = min(_bounds_min.x, p.x)
			_bounds_min.y = min(_bounds_min.y, p.y)
			_bounds_max.x = max(_bounds_max.x, p.x)
			_bounds_max.y = max(_bounds_max.y, p.y)
	queue_redraw()
func _process(_delta: float) -> void:
	queue_redraw()
func _to_map(p: Vector2) -> Vector2:
	var pad: = 16.0
	var span: = _bounds_max - _bounds_min
	var max_span: float = max(max(span.x, span.y), 1.0)
	var avail: = size - Vector2(pad * 2.0, pad * 2.0)
	var sc: float = min(avail.x, avail.y) / max_span
	var offset: = (size - span * sc) * 0.5
	return (p - _bounds_min) * sc + offset
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.14, 0.34, 0.38), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.62, 0.84, 1.0, 0.52), false, 2.0)
	if track_points.size() < 3:
		return
	var mapped: = PackedVector2Array()
	for p in track_points:
		mapped.append(_to_map(p))
	mapped.append(mapped[0])
	draw_polyline(mapped, Color(0.04, 0.12, 0.28, 0.78), 11.0, true)
	draw_polyline(mapped, Color(0.86, 0.94, 1.0, 0.92), 6.5, true)
	var p0: = mapped[0]
	draw_circle(p0, 4.5, Color(1, 1, 1, 0.95))
	for r in racers:
		if r == null or not is_instance_valid(r) or r.is_player:
			continue
		var mp: = _to_map(Vector2(r.global_position.x, r.global_position.z))
		draw_circle(mp, 5.2, Color(0.04, 0.08, 0.16, 0.85))
		draw_circle(mp, 3.8, r.dot_color)
	for r in racers:
		if r == null or not is_instance_valid(r) or not r.is_player:
			continue
		var mp: = _to_map(Vector2(r.global_position.x, r.global_position.z))
		draw_circle(mp, 7.6, Color(1.0, 1.0, 1.0, 0.95))
		draw_circle(mp, 5.6, Color(1.0, 0.82, 0.08) if r.char_id == "lachu" else r.dot_color)
