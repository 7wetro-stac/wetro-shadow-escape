class_name CityGradient
extends Node2D

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var n := 64
	var h := 2000.0
	var w := 4000.0
	for i in range(n):
		var t := float(i) / float(n)
		var top := Color(0.03, 0.04, 0.09, 1.0)
		var bottom := Color(0.10, 0.12, 0.20, 1.0)
		var col := top.lerp(bottom, t)
		draw_rect(Rect2(-w * 0.5, -h * 0.5 + h * t, w, h / float(n) + 1.0), col)
