class_name CityLayer
extends Node2D

@export var seed_value := 1
@export var building_color := Color(0.05, 0.06, 0.10, 1.0)
@export var span := 2400.0
@export var base_y := 560.0
@export var min_h := 120.0
@export var max_h := 360.0
@export var spacing := 90.0

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x := -span * 0.5
	while x < span * 0.5:
		var w := spacing * rng.randf_range(0.7, 1.4)
		var h := rng.randf_range(min_h, max_h)
		_draw_building(rng, x, w, h)
		x += w + rng.randf_range(spacing * 0.2, spacing * 0.6)

func _draw_building(rng: RandomNumberGenerator, x: float, w: float, h: float) -> void:
	var top := base_y - h
	draw_rect(Rect2(x, top, w, h + 400.0), building_color)
	var cap := rng.randf_range(0.0, 8.0)
	draw_rect(Rect2(x + w * 0.3, top - cap, w * 0.4, cap), building_color)
	var win_color := Color(0.12, 0.16, 0.24, 0.5)
	var cw := 4.0
	var ch := 5.0
	var gx := 8.0
	var gy := 11.0
	var wy := top + 10.0
	while wy < base_y - 8.0:
		var wx := x + 6.0
		while wx < x + w - 6.0:
			if rng.randf() < 0.35:
				draw_rect(Rect2(wx, wy, cw, ch), win_color)
			wx += gx
		wy += gy

