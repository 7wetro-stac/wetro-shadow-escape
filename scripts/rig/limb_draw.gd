class_name LimbDraw
extends RefCounted

const OUTLINE_W := 1.6

static func shape(canvas: CanvasItem, pts: PackedVector2Array, fill: Color, outline: Color, rim: Color, outline_w: float = OUTLINE_W) -> void:
	var rim_pts := PackedVector2Array()
	for p in pts:
		rim_pts.append(p + Vector2(-1.2, -1.4))
	canvas.draw_polygon(rim_pts, PackedColorArray([rim]))
	canvas.draw_polygon(pts, PackedColorArray([outline]))
	var inner := PackedVector2Array()
	var cx := 0.0
	var cy := 0.0
	for p in pts:
		cx += p.x
		cy += p.y
	cx /= float(pts.size())
	cy /= float(pts.size())
	for p in pts:
		var dir := Vector2(p.x - cx, p.y - cy)
		if dir.length() > 0.001:
			dir = dir.normalized()
		inner.append(p - dir * outline_w)
	canvas.draw_polygon(inner, PackedColorArray([fill]))
	var closed := PackedVector2Array(pts)
	if pts.size() > 0:
		closed.append(pts[0])
	canvas.draw_polyline(closed, outline, outline_w * 0.6, true)


static func taper(a: Vector2, b: Vector2, wa: float, wb: float) -> PackedVector2Array:
	var dir := b - a
	var len := dir.length()
	if len < 0.001:
		len = 0.001
	var n := Vector2(-dir.y, dir.x) / len
	return PackedVector2Array([a + n * wa * 0.5, b + n * wb * 0.5, b - n * wb * 0.5, a - n * wa * 0.5])


static func limb(canvas: CanvasItem, a: Vector2, b: Vector2, c: Vector2, wa: float, wb: float, wc: float, fill: Color = Tuning.BODY_COLOR, outline: Color = Tuning.OUTLINE_COLOR) -> void:
	shape(canvas, taper(a, b, wa, wb), fill, outline, Tuning.RIM_COLOR)
	shape(canvas, taper(b, c, wb, wc), fill, outline, Tuning.RIM_COLOR)
	joint(canvas, a, wa * 0.5, fill, outline)
	joint(canvas, b, wb * 0.5, fill, outline)
	joint(canvas, c, wc * 0.5, fill, outline)


static func joint(canvas: CanvasItem, p: Vector2, r: float, fill: Color = Tuning.BODY_COLOR, outline: Color = Tuning.OUTLINE_COLOR) -> void:
	canvas.draw_circle(p + Vector2(-1.0, -1.2), r + 1.4, Tuning.RIM_COLOR)
	canvas.draw_circle(p, r + OUTLINE_W, outline)
	canvas.draw_circle(p, r, fill)
