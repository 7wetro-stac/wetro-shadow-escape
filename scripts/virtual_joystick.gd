class_name VirtualJoystick
extends Control

signal flick(direction: Vector2, speed: float)

@export var side: String = "left"
@export var max_radius := 76.0
@export var deadzone := 0.08
@export var base_color := Color(0.10, 0.13, 0.20, 0.55)
@export var ring_color := Color(0.75, 0.85, 1.0, 0.45)
@export var knob_color := Color(0.55, 0.80, 1.0, 0.95)

var value := Vector2.ZERO
var _touch_index := -1
var _mouse_active := false
var _prev_value := Vector2.ZERO
var _prev_time := 0.0
var _start_pos := Vector2.ZERO
var _drag_dist := 0.0
var _flick_armed := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if _touch_index == -1 and not _mouse_active and _inside(event.position):
			_touch_index = event.index
			_start(event.position)
			_set_from_position(event.position)
			accept_event()
	elif event.index == _touch_index:
		_touch_index = -1
		_release()
		accept_event()

func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _touch_index:
		_set_from_position(event.position)
		accept_event()

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		if _touch_index == -1 and not _mouse_active and _inside(event.position):
			_mouse_active = true
			_start(event.position)
			_set_from_position(event.position)
	elif _mouse_active:
		_mouse_active = false
		_release()

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if _mouse_active:
		_set_from_position(event.position)

func _start(global_pos: Vector2) -> void:
	_start_pos = global_pos
	_drag_dist = 0.0
	_prev_value = Vector2.ZERO
	_prev_time = Time.get_ticks_msec() / 1000.0
	_flick_armed = true

func _inside(global_pos: Vector2) -> bool:
	return get_global_rect().has_point(global_pos)

func _set_from_position(global_pos: Vector2) -> void:
	var rect := get_global_rect()
	var offset := global_pos - (rect.position + rect.size * 0.5)
	_drag_dist = maxf(_drag_dist, (global_pos - _start_pos).length())
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius
	value = offset / max_radius
	if value.length() < deadzone:
		value = Vector2.ZERO
	_track_flick()
	queue_redraw()

func _track_flick() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var dt := maxf(now - _prev_time, 0.0001)
	var speed := (value - _prev_value).length() / dt * max_radius
	if value.length() < Tuning.JUMP_NEUTRAL_THRESHOLD:
		_flick_armed = true
	if _flick_armed and value.length() > Tuning.FLICK.dir_min and speed > Tuning.FLICK.min_speed and _drag_dist > Tuning.FLICK.min_distance:
		_flick_armed = false
		flick.emit(value.normalized(), speed)
	_prev_value = value
	_prev_time = now

func _release() -> void:
	value = Vector2.ZERO
	_flick_armed = true
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var knob := center + value * max_radius
	draw_circle(center, max_radius, base_color)
	draw_arc(center, max_radius, 0.0, TAU, 64, ring_color, 2.0, true)
	draw_arc(center, max_radius * 0.62, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.10), 1.5, true)
	draw_circle(knob, max_radius * 0.36, knob_color)
	draw_arc(knob, max_radius * 0.36, 0.0, TAU, 40, ring_color, 2.0, true)
