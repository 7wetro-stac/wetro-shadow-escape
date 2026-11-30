class_name PlayerRig
extends Node2D

var _player: Stickman
var _time := 0.0
var _phase := 0.0
var _glance := 0.0
var _glance_target := 0.0
var _glance_timer := 2.0
var _impact := 0.0
var _was_on_floor := true
var _prev_vy := 0.0
var _prev_state := &"idle"
var _dust := DustSystem.new()
var _tail := TailVerlet.new()
var _trail: AfterimageTrail
var _sx := 1.0
var _sy := 1.0
var _anticipation := 0.0
var _smooth: Dictionary = {}
var _render_pose: Dictionary = {}

func _ready() -> void:
	_player = get_parent() as Stickman
	_trail = AfterimageTrail.new()
	add_child(_trail)

func _process(delta: float) -> void:
	if _player == null:
		return
	_time += delta
	var state := _player.state_name
	var speed := absf(_player.velocity.x)
	var ratio := clampf(speed / Tuning.SPRINT_SPEED, 0.0, 1.0)
	_track_impact(delta, speed)
	_update_squash(delta, state)
	if state == &"run" or state == &"sprint":
		_phase += delta * lerpf(Tuning.RUN_ANIM_MIN, Tuning.RUN_ANIM_MAX, ratio)
	elif state == &"skid":
		_phase += delta * 6.0
	_update_glance(delta, state)
	_update_dust(delta, state, speed)
	var pose := StickmanPose.build(_player, state, _time, _phase, _glance, _impact)
	_pose_smooth(pose, delta)
	_render_pose = _smooth
	var head: Vector2 = _smooth.get("head", Vector2(0.0, -50.0))
	_tail.update(head + Vector2(-float(_player.facing) * 3.0, -2.0), delta, _player.velocity * (1.0 / Tuning.SCALE.rig))
	_update_trail(state)
	_prev_state = state
	queue_redraw()

func _track_impact(delta: float, speed: float) -> void:
	if _player.is_on_floor() and not _was_on_floor:
		_impact = clampf(absf(_prev_vy) / 800.0, 0.2, 1.0)
		if absf(_prev_vy) > Tuning.LAND.high_fall:
			_dust.burst(Vector2(0.0, Tuning.FOOT_Y), Tuning.DUST_ON_CONTACT, _player.facing)
	_was_on_floor = _player.is_on_floor()
	_prev_vy = _player.velocity.y if not _player.is_on_floor() else 0.0
	_impact = move_toward(_impact, 0.0, delta * 4.5)

func _update_squash(delta: float, state: StringName) -> void:
	var target_x := 1.0
	var target_y := 1.0
	if _anticipation > 0.0:
		_anticipation -= delta
		target_x = 1.14
		target_y = 0.82
	if _prev_state != &"jump" and state == &"jump":
		_anticipation = Tuning.LAND_TIME
	if state == &"land" or state == &"stand_up":
		var k := clampf(_impact, 0.0, 1.0)
		target_x = 1.0 + k * 0.28
		target_y = 1.0 - k * 0.32
	if not _player.is_on_floor() and state != &"hanging" and state != &"wall_slide":
		var stretch := clampf(absf(_player.velocity.y) / 900.0, 0.0, 0.16)
		target_y = 1.0 + stretch
		target_x = 1.0 - stretch * 0.5
	var ease := clampf(1.0 - exp(-14.0 * delta), 0.0, 1.0)
	_sx = lerpf(_sx, target_x, ease)
	_sy = lerpf(_sy, target_y, ease)

func _update_glance(delta: float, state: StringName) -> void:
	if state != &"idle":
		_glance_target = 0.0
		_glance = move_toward(_glance, 0.0, delta * 4.0)
		return
	_glance_timer -= delta
	if _glance_timer <= 0.0:
		_glance_timer = randf_range(Tuning.GLANCE_MIN, Tuning.GLANCE_MAX)
		var roll := randf()
		if roll > 0.66:
			_glance_target = Tuning.GLANCE_ANGLE
		elif roll < 0.33:
			_glance_target = -Tuning.GLANCE_ANGLE
		else:
			_glance_target = 0.0
	_glance = move_toward(_glance, _glance_target, delta * 2.5)

func _update_dust(delta: float, state: StringName, speed: float) -> void:
	if not _player.is_on_floor():
		_dust.clear()
	_dust.update(delta, state == &"skid" and _player.is_on_floor(), speed, _player.facing)

func _update_trail(state: StringName) -> void:
	_trail.set_active(_player.is_sprinting() or _player.is_flipping())
	_trail.capture(_render_pose, _player.facing, _sx, _sy, _time)

func _pose_smooth(target: Dictionary, delta: float) -> void:
	var rate := 18.0
	for key in PoseUtil.POINT_KEYS:
		var t: Vector2 = target[key]
		var cur: Vector2 = _smooth.get(key, t)
		_smooth[key] = PoseUtil.smooth(cur, t, delta, rate)

func _draw() -> void:
	if _player == null:
		return
	_dust.draw_on(self)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(Tuning.SCALE.rig * _sx, Tuning.SCALE.rig * _sy))
	BodyDraw.draw_body(self, _render_pose, _tail.output())
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _player.state_name == &"crouch_charge":
		_draw_charge(_player.charge)

func _draw_charge(charge: float) -> void:
	var head: Vector2 = _render_pose.get("head", Vector2(0.0, -50.0)) * Tuning.SCALE.rig
	var w := 44.0
	var bar := Rect2(head.x - w * 0.5, head.y - Tuning.HEAD_R * Tuning.SCALE.rig - 14.0, w, 7.0)
	draw_rect(bar, Color(0.03, 0.04, 0.07, 0.85))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * charge, bar.size.y)), Tuning.CHARGE_COLOR)
	draw_rect(bar, Color(1.0, 1.0, 1.0, 0.35), false, 1.5)
