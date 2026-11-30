class_name DustSystem
extends RefCounted

var particles: Array = []
var timer := 0.0

func clear() -> void:
	particles.clear()
	timer = 0.0

func burst(at: Vector2, count: int, facing: int) -> void:
	for _i in count:
		var life := Tuning.DUST_LIFE * randf_range(0.6, 1.0)
		particles.append({
			"pos": at + Vector2(randf_range(-7.0, 7.0), 0.0),
			"vel": Vector2(-facing * randf_range(30.0, 90.0), -randf_range(10.0, 45.0)),
			"life": life, "max": life, "radius": randf_range(1.5, 3.2)
		})

func update(delta: float, active: bool, speed: float, facing: int) -> void:
	timer -= delta
	if active and speed > Tuning.SKID_MIN_SPEED * 0.5 and timer <= 0.0:
		timer = Tuning.DUST_INTERVAL
		burst(Vector2(randf_range(-7.0, 7.0), Tuning.FOOT_Y), Tuning.DUST_PER_BURST, facing)
	for p in particles:
		var pos: Vector2 = p["pos"]
		var vel: Vector2 = p["vel"]
		var radius: float = p["radius"]
		pos += vel * delta
		pos.y = minf(pos.y, -radius - 0.5)
		vel.y += Tuning.DUST_GRAVITY * delta
		p["pos"] = pos
		p["vel"] = vel
		p["life"] = p["life"] - delta
	for i in range(particles.size() - 1, -1, -1):
		if particles[i]["life"] <= 0.0:
			particles.remove_at(i)

func draw_on(canvas: CanvasItem) -> void:
	for p in particles:
		var alpha := clampf(p["life"] / p["max"], 0.0, 1.0) * 0.55
		var color := Color(Tuning.DUST_COLOR.r, Tuning.DUST_COLOR.g, Tuning.DUST_COLOR.b, alpha)
		canvas.draw_circle(p["pos"], p["radius"], color)
