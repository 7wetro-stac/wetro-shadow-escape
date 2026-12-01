class_name Stickman
extends CharacterBody2D

@export var joystick_path: NodePath = ^"../UI/Joystick"
@export var run_speed := 250.0
@export var sprint_speed := 430.0
@export var acceleration := 1500.0
@export var friction := 1900.0
@export var gravity := 1800.0
@export var jump_velocity := -720.0
@export var charge_time := 0.9
@export var charge_jump_multiplier := 1.414
@export var charge_move_scale := 0.4

var joystick: VirtualJoystick
var facing := 1
var charge := 0.0
var charging := false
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
	if charging:
		target_speed *= charge_move_scale

	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * target_speed, acceleration * control * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * control * delta)

	if not is_on_floor():
		velocity.y += gravity * delta
		charging = false
		charge = 0.0
	else:
		_update_charge(input, delta)

	if input.y < -0.55 and jump_armed and not charging:
		velocity.y = jump_velocity
		jump_armed = false
	if input.y > -0.35:
		jump_armed = true

	move_and_slide()

	if global_position.y > 900.0:
		global_position = _spawn
		velocity = Vector2.ZERO


func _update_charge(input: Vector2, delta: float) -> void:
	if not charging and input.y > 0.6:
		charging = true
		charge = 0.0
	if not charging:
		return
	charge = minf(charge + delta / charge_time, 1.0)
	if input.y < 0.25:
		velocity.y = jump_velocity * lerpf(1.0, charge_jump_multiplier, charge)
		charging = false
		charge = 0.0
		jump_armed = false
