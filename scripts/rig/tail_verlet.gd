class_name TailVerlet
extends RefCounted

var points: Array = []
var prev: Array = []
var _n: int = Tuning.TAIL.points

func reset(anchor: Vector2) -> void:
	points = []
	prev = []
	for i in range(_n):
		var p := anchor + Vector2(-float(i) * Tuning.TAIL.segment * 0.5, float(i) * 1.5)
		points.append(p)
		prev.append(p)

func update(anchor: Vector2, dt: float, velocity: Vector2) -> void:
	if points.is_empty():
		reset(anchor)
	if points.size() != _n:
		reset(anchor)
	var seg := Tuning.TAIL.segment
	var damping := Tuning.TAIL.damping
	var gravity := Tuning.TAIL.gravity
	var wind := -velocity * Tuning.TAIL.speed_react
	points[0] = anchor
	prev[0] = anchor
	for i in range(1, _n):
		var p: Vector2 = points[i]
		var old: Vector2 = prev[i]
		var accel := Vector2(0.0, gravity) + wind
		var next := p + (p - old) * damping + accel * dt * dt
		prev[i] = p
		points[i] = next
	for _iter in range(3):
		points[0] = anchor
		for i in range(1, _n):
			_constrain(i, i - 1, seg)
		points[0] = anchor
		for i in range(_n - 1, 0, -1):
			_constrain(i, i - 1, seg)

func _constrain(i: int, parent: int, seg: float) -> void:
	var p: Vector2 = points[i]
	var q: Vector2 = points[parent]
	var d := p - q
	var dist := d.length()
	if dist < 0.001:
		return
	var diff := (dist - seg) / dist
	if parent == 0:
		points[i] = p - d * diff
	else:
		points[i] = p - d * diff * 0.5
		points[parent] = q + d * diff * 0.5

func output() -> Array:
	return points
