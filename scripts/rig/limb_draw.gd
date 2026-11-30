class_name LimbDraw
extends RefCounted


static func limb(canvas: CanvasItem, a: Vector2, b: Vector2, c: Vector2, width: float) -> void:
	var upper := width + 1.6
	var lower := maxf(width - 0.8, 2.0)
	var joint := maxf(upper, lower) * 0.5
	var dark: Color = Tuning.OUTLINE_COLOR
	var light: Color = Tuning.BODY_COLOR
	canvas.draw_line(a, b, dark, upper + 4.0, true)
	canvas.draw_line(b, c, dark, lower + 4.0, true)
	canvas.draw_circle(a, joint + 2.0, dark)
	canvas.draw_circle(b, joint + 2.0, dark)
	canvas.draw_circle(c, joint + 2.0, dark)
	canvas.draw_line(a, b, light, upper, true)
	canvas.draw_line(b, c, light, lower, true)
	canvas.draw_circle(a, joint, light)
	canvas.draw_circle(b, joint, light)
	canvas.draw_circle(c, joint, light)


static func arm(canvas: CanvasItem, shoulder: Vector2, upper: float, lower: float) -> Vector2:
	var elbow := shoulder + Vector2.from_angle(upper) * Tuning.UPPER_ARM
	var wrist := elbow + Vector2.from_angle(lower) * Tuning.FOREARM
	limb(canvas, shoulder, elbow, wrist, 4.0)
	var hand := wrist + Vector2.from_angle(lower) * 2.2
	canvas.draw_circle(hand, 4.8, Tuning.OUTLINE_COLOR)
	canvas.draw_circle(hand, 2.7, Tuning.BODY_COLOR)
	return hand


static func shoe(canvas: CanvasItem, ankle: Vector2, facing: int) -> void:
	var dir := 1.0 if facing >= 0 else -1.0
	var toe := ankle + Vector2(dir * 5.5, 0.0)
	canvas.draw_line(ankle, toe, Tuning.OUTLINE_COLOR, 8.0, true)
	canvas.draw_line(ankle, toe, Tuning.BODY_COLOR, 4.0, true)
