class_name BodyDraw
extends RefCounted

const FACE_COLOR := Color(0.97, 0.95, 0.90)
const BAND_COLOR := Color(0.78, 0.14, 0.18)


static func torso(canvas: CanvasItem, pose: Dictionary) -> void:
	var hip: Vector2 = pose.hip
	var neck: Vector2 = pose.neck
	var chest := hip.lerp(neck, 0.6)
	var dark: Color = Tuning.OUTLINE_COLOR
	var light: Color = Tuning.BODY_COLOR
	canvas.draw_line(hip, chest, dark, 14.0, true)
	canvas.draw_line(chest, neck, dark, 17.0, true)
	canvas.draw_circle(chest, 7.0, dark)
	canvas.draw_line(hip, chest, light, 10.0, true)
	canvas.draw_line(chest, neck, light, 13.0, true)
	canvas.draw_circle(chest, 5.0, light)


static func head(canvas: CanvasItem, pose: Dictionary) -> void:
	var neck: Vector2 = pose.neck
	var center: Vector2 = pose.head
	var dir := (center - neck).normalized()
	var rot := dir.angle() + PI * 0.5
	var radius: float = Tuning.HEAD_R
	var dark: Color = Tuning.OUTLINE_COLOR
	var light: Color = Tuning.BODY_COLOR
	canvas.draw_line(neck, center, dark, 8.0, true)
	canvas.draw_line(neck, center, light, 4.5, true)
	canvas.draw_circle(center, radius + 2.5, dark)
	canvas.draw_circle(center, radius, light)
	canvas.draw_set_transform(center, rot, Vector2(0.82, 1.0))
	canvas.draw_circle(Vector2(0.0, 2.0), radius * 0.56, FACE_COLOR)
	canvas.draw_set_transform(center, rot, Vector2.ONE)
	_arc(canvas, radius - 0.8, PI * 1.02, TAU - 0.12, 10, dark, 3.6)
	_arc(canvas, radius - 2.8, PI * 1.10, TAU - 0.22, 8, dark, 2.0)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	canvas.draw_circle(center + pose.eye, 1.4, dark)


static func neck_band(canvas: CanvasItem, pose: Dictionary) -> void:
	var hip: Vector2 = pose.hip
	var neck: Vector2 = pose.neck
	var dir := (neck - hip).normalized()
	var side := Vector2(-dir.y, dir.x)
	var center := neck - dir * 2.0
	var a := center - side * 6.0
	var b := center + side * 6.0
	canvas.draw_line(a, b, Tuning.OUTLINE_COLOR, 6.5, true)
	canvas.draw_line(a, b, BAND_COLOR, 3.5, true)


static func _arc(canvas: CanvasItem, radius: float, from: float, to: float, steps: int, color: Color, width: float) -> void:
	var prev := Vector2.from_angle(from) * radius
	for i in range(1, steps + 1):
		var angle := lerpf(from, to, float(i) / float(steps))
		var next := Vector2.from_angle(angle) * radius
		canvas.draw_line(prev, next, color, width, true)
		prev = next
