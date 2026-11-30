class_name BodyDraw
extends RefCounted

const WAIST_W := 7.0
const CHEST_W := 12.0
const SHOULDER_W := 5.0
const TORSO_TOP_PAD := 1.5
const LIMB_W := 6.0
const LIMB_W_END := 3.2
const FIST_R := 3.4
const SHOE_LEN := 6.5
const SHOE_H := 3.2

static func draw_body(canvas: CanvasItem, pose: Dictionary, tail: Array) -> void:
	_draw_tail(canvas, tail)
	_leg(canvas, pose.hip, pose.knee_a, pose.foot_a)
	_leg(canvas, pose.hip, pose.knee_b, pose.foot_b)
	LimbDraw.limb(canvas, pose.shoulder_a, pose.elbow_a, pose.hand_a, LIMB_W, 4.2, LIMB_W_END)
	_torso(canvas, pose)
	_head(canvas, pose)
	LimbDraw.limb(canvas, pose.shoulder_b, pose.elbow_b, pose.hand_b, LIMB_W, 4.2, LIMB_W_END)
	_fist(canvas, pose.hand_a)
	_fist(canvas, pose.hand_b)

static func _leg(canvas: CanvasItem, hip: Vector2, knee: Vector2, foot: Vector2) -> void:
	LimbDraw.limb(canvas, hip, knee, foot, LIMB_W + 1.5, 4.4, LIMB_W_END)
	_shoe(canvas, foot)

static func _torso(canvas: CanvasItem, pose: Dictionary) -> void:
	var hip: Vector2 = pose.hip
	var neck: Vector2 = pose.neck
	var dir := neck - hip
	var n := Vector2.ZERO
	if dir.length() > 0.001:
		n = Vector2(-dir.y, dir.x).normalized()
	var top := neck + Vector2(0.0, TORSO_TOP_PAD)
	var shoulder_a: Vector2 = pose.shoulder_a
	var shoulder_b: Vector2 = pose.shoulder_b
	var pts := PackedVector2Array([
		hip + n * WAIST_W, shoulder_a.lerp(top, 0.3) + n * CHEST_W, shoulder_b.lerp(top, 0.3) - n * CHEST_W, hip - n * WAIST_W,
		shoulder_b + Vector2(0.0, 0.5), shoulder_a + Vector2(0.0, 0.5)
	])
	var rim := PackedVector2Array()
	for p in pts:
		rim.append(p + Vector2(-1.2, -1.4))
	canvas.draw_polygon(rim, PackedColorArray([Tuning.RIM_COLOR]))
	canvas.draw_polygon(pts, PackedColorArray([Tuning.OUTLINE_COLOR]))
	canvas.draw_polygon(pts, PackedColorArray([Tuning.BODY_COLOR]))
	canvas.draw_polyline(PackedVector2Array(pts + PackedVector2Array([pts[0]])), Tuning.OUTLINE_COLOR, LimbDraw.OUTLINE_W * 0.6, true)

static func _head(canvas: CanvasItem, pose: Dictionary) -> void:
	var head: Vector2 = pose.head
	var r := Tuning.HEAD_R
	canvas.draw_circle(head + Vector2(-1.2, -1.4), r + LimbDraw.OUTLINE_W + 0.8, Tuning.RIM_COLOR)
	canvas.draw_circle(head, r + LimbDraw.OUTLINE_W, Tuning.OUTLINE_COLOR)
	canvas.draw_circle(head, r, Tuning.BODY_COLOR)
	var eye: Vector2 = pose.eye
	canvas.draw_circle(head + eye, 1.3, Tuning.OUTLINE_COLOR)
	var band_top := PackedVector2Array([head + Vector2(-r, -r * 0.45), head + Vector2(r, -r * 0.45), head + Vector2(r, -r * 0.15), head + Vector2(-r, -r * 0.15)])
	canvas.draw_polygon(band_top, PackedColorArray([Tuning.HEADBAND_COLOR]))

static func _fist(canvas: CanvasItem, hand: Vector2) -> void:
	canvas.draw_circle(hand + Vector2(-0.8, -1.0), FIST_R + 1.2, Tuning.RIM_COLOR)
	canvas.draw_circle(hand, FIST_R + 1.0, Tuning.OUTLINE_COLOR)
	canvas.draw_circle(hand, FIST_R, Tuning.BODY_COLOR)

static func _shoe(canvas: CanvasItem, foot: Vector2) -> void:
	var rect := Rect2(foot.x - 1.0, minf(foot.y - SHOE_H * 0.4, -0.6 - SHOE_H), SHOE_LEN, SHOE_H)
	canvas.draw_rect(rect, Tuning.SHOE_COLOR)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, rect.size.y - 1.0), Vector2(rect.size.x, 1.2)), Tuning.OUTLINE_COLOR)
	canvas.draw_rect(rect, Tuning.OUTLINE_COLOR, false, 1.0)

static func _draw_tail(canvas: CanvasItem, tail: Array) -> void:
	if tail.size() < 2:
		return
	for i in range(1, tail.size()):
		var a: Vector2 = tail[i - 1]
		var b: Vector2 = tail[i]
		var w0 := lerpf(3.0, 0.6, float(i - 1) / float(tail.size()))
		var w1 := lerpf(3.0, 0.6, float(i) / float(tail.size()))
		LimbDraw.shape(canvas, LimbDraw.taper(a, b, w0, w1), Tuning.HEADBAND_COLOR, Tuning.OUTLINE_COLOR, Tuning.RIM_COLOR, 0.8)
