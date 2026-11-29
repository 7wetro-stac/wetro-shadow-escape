extends Node2D

enum State { IDLE, RUN, SPRINT, JUMP, FALL, LAND }

@export var body_color := Color(0.92, 0.95, 1.0)
@export var outline_color := Color(0.07, 0.09, 0.15)
@export var charge_color := Color(0.35, 0.92, 0.62)

const HIP_H = 29.0
const TORSO = 24.0
const HEAD_R = 8.0
const THIGH = 17.0
const SHIN = 17.0
const UPPER_ARM = 13.0
const FOREARM = 13.0

var state := State.IDLE
var phase := 0.0
var _time := 0.0
var _prev_vy := 0.0
var _was_on_floor := true
var _land := 0.0
var _player: Stickman


func _ready() -> void:
	_player = get_parent() as Stickman


func _process(delta: float) -> void:
	if _player == null:
		return
	_time += delta
	var on_floor := _player.is_on_floor()
	var speed := absf(_player.velocity.x)
	var ratio := clampf(speed / _player.sprint_speed, 0.0, 1.0)
	if on_floor and not _was_on_floor:
		_land = clampf(absf(_prev_vy) / 800.0, 0.2, 1.0)
	_was_on_floor = on_floor
	_prev_vy = _player.velocity.y if not on_floor else 0.0
	_land = move_toward(_land, 0.0, delta * 4.5)
	if not on_floor:
		state = State.JUMP if _player.velocity.y < 0.0 else State.FALL
	elif _land > 0.05:
		state = State.LAND
	elif speed > 8.0:
		state = State.SPRINT if ratio > 0.72 else State.RUN
	else:
		state = State.IDLE
	var moving := state == State.RUN or state == State.SPRINT
	phase += delta * ((3.0 + 11.0 * ratio) if moving else 1.6)
	queue_redraw()


func _draw() -> void:
	if _player == null:
		return
	var ratio := clampf(absf(_player.velocity.x) / _player.sprint_speed, 0.0, 1.0)
	var facing := _player.facing
	var charging := _player.charging
	var charge := _player.charge
	var crouch := charge * 10.0 if charging else 0.0
	var squash := _land * 7.0
	var bob := sin(_time * 2.2) * 0.6 if state == State.IDLE else 0.0
	if state == State.RUN or state == State.SPRINT:
		bob = sin(phase * 2.0) * 1.4 * ratio
	var hip := Vector2(0.0, -(HIP_H - crouch - squash) + bob)
	var lean := facing * (ratio * 6.0 + (3.0 if state == State.SPRINT else 0.0) + charge * 3.0)
	var neck := hip + Vector2(lean * 0.7, -(TORSO - squash * 0.35))
	var head := neck + Vector2(lean * 0.45, -HEAD_R - 2.0)
	var stride := 4.0 + 14.0 * ratio
	var lift := 3.0 + 6.0 * ratio
	var foot_a := Vector2(-4.0, 0.0)
	var foot_b := Vector2(4.0, 0.0)
	if state == State.RUN or state == State.SPRINT:
		foot_a = Vector2(cos(phase) * stride * facing, -maxf(0.0, -sin(phase)) * lift)
		foot_b = Vector2(cos(phase + PI) * stride * facing, -maxf(0.0, -sin(phase + PI)) * lift)
	elif state == State.JUMP or state == State.FALL:
		var tuck := 6.0 if state == State.JUMP else 0.0
		foot_a = Vector2(-5.0 * facing, -tuck)
		foot_b = Vector2(6.0 * facing, -tuck * 0.5 - 1.0)
	elif state == State.LAND:
		foot_a = Vector2(-6.0 - _land * 2.0, 0.0)
		foot_b = Vector2(6.0 + _land * 2.0, 0.0)
	var knee_a := _solve_ik(hip, foot_a, -facing)
	var knee_b := _solve_ik(hip, foot_b, -facing)
	var amp := (0.25 + 0.75 * ratio) if (state == State.RUN or state == State.SPRINT) else 0.05
	var swing_a := sin(phase + PI) * amp
	var swing_b := sin(phase) * amp
	var elbow := 0.25 + 0.55 * ratio
	if state == State.JUMP or state == State.FALL:
		swing_a = 1.45
		swing_b = 1.2
		elbow = 0.45
	elif state == State.LAND:
		swing_a = 0.75
		swing_b = 0.55
		elbow = 0.85
	if charging:
		swing_a = -0.75 * charge
		swing_b = -0.6 * charge
		elbow = 0.45 + 0.35 * charge
	draw_set_transform(Vector2(0.0, 1.0), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 11.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_limb(hip, knee_a, foot_a, 5.0)
	_arm(neck, swing_a, elbow, facing)
	_limb(hip, neck, neck, 6.0)
	_limb(hip, knee_b, foot_b, 5.0)
	_limb(neck, head, head, 4.0)
	draw_circle(head, HEAD_R + 1.5, outline_color)
	draw_circle(head, HEAD_R, body_color)
	draw_circle(head + Vector2(3.0 * facing, -1.0), 1.3, outline_color)
	_arm(neck, swing_b, elbow, facing)
	if charging:
		_charge_bar(head, charge)


func _solve_ik(hip: Vector2, target: Vector2, bend: float) -> Vector2:
	var offset := target - hip
	var d := clampf(offset.length(), absf(THIGH - SHIN) + 0.01, THIGH + SHIN - 0.01)
	var cos_angle := clampf((THIGH * THIGH + d * d - SHIN * SHIN) / (2.0 * THIGH * d), -1.0, 1.0)
	return hip + Vector2.from_angle(offset.angle() + bend * acos(cos_angle)) * THIGH


func _limb(a: Vector2, b: Vector2, c: Vector2, width: float) -> void:
	var joints: Array[Vector2] = [a, b, c]
	draw_line(a, b, outline_color, width + 3.0, true)
	draw_line(b, c, outline_color, width + 3.0, true)
	for p in joints:
		draw_circle(p, (width + 3.0) * 0.5, outline_color)
	draw_line(a, b, body_color, width, true)
	draw_line(b, c, body_color, width, true)
	for p in joints:
		draw_circle(p, width * 0.5, body_color)


func _arm(shoulder: Vector2, swing: float, bend: float, facing: int) -> void:
	var angle := PI * 0.5 - swing * facing
	var elbow := shoulder + Vector2.from_angle(angle) * UPPER_ARM
	var hand := elbow + Vector2.from_angle(angle - bend * facing) * FOREARM
	_limb(shoulder, elbow, hand, 4.0)


func _charge_bar(head: Vector2, charge: float) -> void:
	var bar := Rect2(head.x - 22.0, head.y - HEAD_R - 18.0, 44.0, 7.0)
	draw_rect(bar, Color(0.03, 0.04, 0.07, 0.85))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * charge, bar.size.y)), charge_color)
	draw_rect(bar, Color(1.0, 1.0, 1.0, 0.35), false, 1.5)
