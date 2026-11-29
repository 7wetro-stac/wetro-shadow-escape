extends CharacterBody2D

@export var joystick_path: NodePath = ^"../UI/Joystick"
@export var run_speed := 250.0
@export var sprint_speed := 430.0
@export var acceleration := 1500.0
@export var friction := 1900.0
@export var gravity := 1800.0
@export var jump_velocity := -720.0
@export var body_color := Color(0.92, 0.95, 1.0)
@export var outline_color := Color(0.07, 0.09, 0.15)

var joystick: VirtualJoystick
var facing := 1
var anim_phase := 0.0
var jump_armed := true
var _spawn := Vector2.ZERO


func _ready() -> void:
	_spawn = global_position
	joystick = get_node_or_null(joystick_path) as VirtualJoystick


func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if is_instance_valid(joystick):
		input = joystick.value

	var dir := 0.0
	if absf(input.x) > 0.15:
		dir = signf(input.x)
		facing = int(signf(dir))

	var strength := clampf(absf(input.x), 0.0, 1.0)
	var sprint := smoothstep(0.72, 1.0, strength)
	var target_speed := run_speed + (sprint_speed - run_speed) * sprint
	var control := 1.0 if is_on_floor() else 0.55

	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * target_speed, acceleration * control * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * control * delta)

	if not is_on_floor():
		velocity.y += gravity * delta
	elif input.y < -0.55 and jump_armed:
		velocity.y = jump_velocity
		jump_armed = false
	if input.y > -0.35:
		jump_armed = true

	move_and_slide()

	var speed_ratio := clampf(absf(velocity.x) / sprint_speed, 0.0, 1.0)
	if is_on_floor():
		anim_phase += delta * (2.0 + 13.0 * speed_ratio)
	else:
		anim_phase += delta * 2.0

	if global_position.y > 900.0:
		global_position = _spawn
		velocity = Vector2.ZERO

	queue_redraw()


func _draw() -> void:
	var speed_ratio := clampf(absf(velocity.x) / sprint_speed, 0.0, 1.0)
	var swing := sin(anim_phase) * (3.0 + 13.0 * speed_ratio) * facing
	if not is_on_floor():
		swing = 10.0 * facing

	var hip := Vector2(0.0, -30.0)
	var shoulder := Vector2(0.0, -54.0)
	var head := Vector2(0.0, -65.0)

	draw_set_transform(Vector2(0.0, 2.0), 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 11.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_limb(hip, hip + Vector2(swing * 0.55, 15.0), Vector2(swing, 30.0), 5.0)
	_limb(hip, hip + Vector2(-swing * 0.55, 15.0), Vector2(-swing, 30.0), 5.0)

	draw_line(hip, shoulder, outline_color, 7.0, true)
	draw_line(hip, shoulder, body_color, 4.0, true)

	var arm := swing * 0.85
	_limb(shoulder, shoulder + Vector2(arm * 0.5, 13.0), Vector2(arm, 25.0), 4.0)
	_limb(shoulder, shoulder + Vector2(-arm * 0.5, 13.0), Vector2(-arm, 25.0), 4.0)

	draw_circle(head, 9.5, outline_color)
	draw_circle(head, 7.0, body_color)


func _limb(a: Vector2, b: Vector2, c: Vector2, width: float) -> void:
	draw_line(a, b, outline_color, width + 3.0, true)
	draw_line(b, c, outline_color, width + 3.0, true)
	draw_line(a, b, body_color, width, true)
	draw_line(b, c, body_color, width, true)
