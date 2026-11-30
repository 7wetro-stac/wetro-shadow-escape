class_name Platform
extends StaticBody2D

@export var size: Vector2 = Vector2(200.0, 24.0)
@export var color := Color(0.14, 0.17, 0.25, 1.0)
@export var rim_color := Color(0.55, 0.92, 0.78, 1.0)

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	queue_redraw()

func _draw() -> void:
	var half := size * 0.5
	draw_rect(Rect2(-half.x, -half.y, size.x, size.y), color)
	draw_rect(Rect2(-half.x - 1.0, -half.y - 3.0, size.x + 2.0, 4.0), rim_color)
	draw_rect(Rect2(-half.x, -half.y + size.y - 1.0, size.x, 1.5), Color(0.0, 0.0, 0.0, 0.3))
