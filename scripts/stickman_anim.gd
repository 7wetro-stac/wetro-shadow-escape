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
var _dust := DustSystem.new()


func _ready() -> void:
	_player = get_parent() as Stickman
	_setup_camera()


func _setup_camera() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		cam = find_child("Camera2D", true, false) as Camera2D
		if cam != null:
			cam.make_current()
	if cam == null:
		cam = Camera2D.new()
		cam.name = "Camera2D"
		cam.position = Vector2(0.0, -32.0)
		add_child(cam)
		cam.make_current()
	cam.zoom = Vector2(1.8, 1.8)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0


func _process(delta: float) -> void:
	if _player == null:
		return
	_time += delta
	var state := _player.state_name
	var speed := absf(_player.velocity.x)
	var ratio := clampf(speed / Tuning.SPRINT_SPEED, 0.0, 1.0)
	if _player.is_on_floor() and not _was_on_floor:
		_impact = clampf(absf(_prev_vy) / 800.0, 0.2, 1.0)
	_was_on_floor = _player.is_on_floor()
	_prev_vy = _player.velocity.y if not _player.is_on_floor() else 0.0
	_impact = move_toward(_impact, 0.0, delta * 4.5)
	if state == &"run" or state == &"sprint":
		_phase += delta * lerpf(Tuning.RUN_ANIM_MIN, Tuning.RUN_ANIM_MAX, ratio)
	elif state == &"skid":
		_phase += delta * 6.0
	_update_glance(delta, state)
	if not _player.is_on_floor():
		_dust.clear()
	_dust.update(delta, state == &"skid" and _player.is_on_floor(), speed, _player.facing)
	queue_redraw()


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


func _draw() -> void:
	if _player == null:
		return
	var pose := StickmanPose.build(_player, _player.state_name, _time, _phase, _glance, _impact)
	_draw_shadow()
	_dust.draw_on(self)
	var shoulder: Vector2 = pose.neck
	var facing := _player.facing
	LimbDraw.limb(self, pose.hip, pose.knee_a, pose.foot_a, 5.0)
	LimbDraw.shoe(self, pose.foot_a, facing)
	LimbDraw.arm(self, shoulder, pose.arm_a_upper, pose.arm_a_lower)
	BodyDraw.torso(self, pose)
	LimbDraw.limb(self, pose.hip, pose.knee_b, pose.foot_b, 5.0)
	LimbDraw.shoe(self, pose.foot_b, facing)
	BodyDraw.head(self, pose)
	BodyDraw.neck_band(self, pose)
	LimbDraw.arm(self, shoulder, pose.arm_b_upper, pose.arm_b_lower)
	if _player.state_name == &"crouch_charge":
		_draw_charge(pose.head, _player.charge)


func _draw_shadow() -> void:
	if not _player.is_on_floor():
		return
	draw_set_transform(Vector2(0.0, -2.0), 0.0, Vector2(1.0, 0.18))
	draw_circle(Vector2.ZERO, 11.0, Tuning.SHADOW_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_charge(head: Vector2, charge: float) -> void:
	var bar := Rect2(head.x - 22.0, head.y - Tuning.HEAD_R - 18.0, 44.0, 7.0)
	draw_rect(bar, Color(0.03, 0.04, 0.07, 0.85))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * charge, bar.size.y)), Tuning.CHARGE_COLOR)
	draw_rect(bar, Color(1.0, 1.0, 1.0, 0.35), false, 1.5)
