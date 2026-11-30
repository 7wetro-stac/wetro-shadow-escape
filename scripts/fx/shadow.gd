class_name GroundShadow
extends Node2D

var _player: Stickman
var _ground_y := 0.0
var _scale := 1.0
var _alpha := 0.25

func _ready() -> void:
	_player = get_parent() as Stickman

func _process(delta: float) -> void:
	if _player == null:
		return
	_update_shadow()
	queue_redraw()

func _update_shadow() -> void:
	var origin := _player.global_position
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(origin, origin + Vector2(0.0, Tuning.SHADOW.max_dist), 1, [_player.get_rid()])
	var space: PhysicsDirectSpaceState2D = _player.get_world_2d().direct_space_state
	var hit := space.intersect_ray(query)
	var dist := Tuning.SHADOW.max_dist
	var ground_global := origin + Vector2(0.0, dist)
	if not hit.is_empty():
		ground_global = hit["position"]
		dist = clampf((ground_global.y - origin.y), 0.0, Tuning.SHADOW.max_dist)
	var f := clampf(1.0 - dist / Tuning.SHADOW.max_dist, Tuning.SHADOW.min_scale, 1.0)
	_scale = f
	_alpha = lerpf(0.05, Tuning.SHADOW.alpha, f)
	_ground_y = _player.to_local(ground_global).y

func _draw() -> void:
	if _player == null:
		return
	draw_set_transform(Vector2(0.0, _ground_y), 0.0, Vector2(_scale, _scale))
	draw_polygon(_ellipse(Tuning.SHADOW.rx, Tuning.SHADOW.ry), PackedColorArray([Color(0.0, 0.0, 0.0, _alpha)]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _ellipse(rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 24
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	return pts
