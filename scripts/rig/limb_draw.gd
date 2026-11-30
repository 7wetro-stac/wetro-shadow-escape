class_name LimbDraw
extends RefCounted

static func limb(canvas: CanvasItem, a: Vector2, b: Vector2, c: Vector2, width: float) -> void:
	canvas.draw_line(a, b, Tuning.OUTLINE_COLOR, width + 3.0, true)
	canvas.draw_line(b, c, Tuning.OUTLINE_COLOR, width + 3.0, true)
	for p in [a, b, c]:
		canvas.draw_circle(p, (width + 3.0) * 0.5, Tuning.OUTLINE_COLOR)
	canvas.draw_line(a, b, Tuning.BODY_COLOR, width, true)
	canvas.draw_line(b, c, Tuning.BODY_COLOR, width, true)
	for p in [a, b, c]:
		canvas.draw_circle(p, width * 0.5, Tuning.BODY_COLOR)

static func arm(canvas: CanvasItem, shoulder: Vector2, upper: float, lower: float) -> Vector2:
	var elbow := shoulder + Vector2.from_angle(upper) * Tuning.UPPER_ARM
	var hand := elbow + Vector2.from_angle(lower) * Tuning.FOREARM
	limb(canvas, shoulder, elbow, hand, 4.0)
	canvas.draw_circle(hand, 2.8, Tuning.BODY_COLOR)
	canvas.draw_arc(hand, 2.8, 0.0, TAU, 16, Tuning.OUTLINE_COLOR, 1.2, true)
	return hand
