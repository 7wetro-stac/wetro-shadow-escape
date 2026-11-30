class_name AfterimageTrail
extends Node2D

const GHOST_COLOR := Color(0.6, 0.9, 1.0, 1.0)

var _active := false
var _timer := 0.0
var _snaps: Array = []

func set_active(value: bool) -> void:
	_active = value

func capture(pose: Dictionary, facing: int, sx: float, sy: float, time: float) -> void:
	if not _active:
		return
	if _timer > 0.0:
		return
	_timer = Tuning.AFTERIMAGE.interval
	var copy: Dictionary = {}
	for key in pose.keys():
		copy[key] = pose[key]
	_snaps.append({"pose": copy, "facing": facing, "sx": sx, "sy": sy, "age": 0.0})
	while _snaps.size() > 12:
		_snaps.remove_at(0)

func _process(delta: float) -> void:
	_timer -= delta
	for snap in _snaps:
		snap["age"] = snap["age"] + delta
	var i := _snaps.size() - 1
	while i >= 0:
		if _snaps[i]["age"] >= Tuning.AFTERIMAGE.life:
			_snaps.remove_at(i)
		i -= 1
	queue_redraw()

func _draw() -> void:
	for snap in _snaps:
		var age := snap["age"]
		var alpha := clampf(1.0 - age / Tuning.AFTERIMAGE.life, 0.0, 1.0) * Tuning.AFTERIMAGE.alpha
		_draw_ghost(snap["pose"], snap["facing"], snap["sx"], snap["sy"], alpha)

func _draw_ghost(pose: Dictionary, facing: int, sx: float, sy: float, alpha: float) -> void:
	var s := Tuning.SCALE.rig
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s * sx, s * sy))
	var col := Color(GHOST_COLOR.r, GHOST_COLOR.g, GHOST_COLOR.b, alpha)
	var hip: Vector2 = pose.get("hip", Vector2.ZERO)
	var neck: Vector2 = pose.get("neck", Vector2(0.0, -Tuning.TORSO))
	var head: Vector2 = pose.get("head", Vector2.ZERO)
	var n := Vector2(-1.0, 0.0)
	var dir := neck - hip
	if dir.length() > 0.001:
		n = Vector2(-dir.y, dir.x).normalized()
	var torso := PackedVector2Array([hip + n * 7.0, neck + n * 11.0, neck - n * 11.0, hip - n * 7.0])
	draw_polygon(torso, PackedColorArray([col]))
	draw_circle(head, Tuning.HEAD_R, col)
	_draw_limb(pose.get("hip", Vector2.ZERO), pose.get("knee_a", Vector2.ZERO), pose.get("foot_a", Vector2.ZERO), col)
	_draw_limb(pose.get("hip", Vector2.ZERO), pose.get("knee_b", Vector2.ZERO), pose.get("foot_b", Vector2.ZERO), col)
	_draw_limb(pose.get("shoulder_a", neck), pose.get("elbow_a", neck), pose.get("hand_a", neck), col)
	_draw_limb(pose.get("shoulder_b", neck), pose.get("elbow_b", neck), pose.get("hand_b", neck), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_limb(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	draw_polygon(LimbDraw.taper(a, b, 5.0, 3.0), PackedColorArray([col]))
	draw_polygon(LimbDraw.taper(b, c, 3.0, 2.0), PackedColorArray([col]))
