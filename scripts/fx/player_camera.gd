class_name PlayerCamera
extends Camera2D

var _player: Stickman
var _lookahead := Vector2.ZERO
var _shake_amount := 0.0
var _punch := 0.0
var _base_zoom := Tuning.CAMERA.zoom

func _ready() -> void:
	_player = get_parent() as Stickman
	zoom = Vector2(_base_zoom, _base_zoom)
	position_smoothing_enabled = true
	position_smoothing_speed = Tuning.CAMERA.smooth
	make_current()

func _process(delta: float) -> void:
	if _player == null:
		return
	_update_lookahead(delta)
	_update_zoom(delta)
	_update_shake(delta)

func _update_lookahead(delta: float) -> void:
	var dir := Vector2(_player.velocity.x, 0.0)
	var target := Vector2.ZERO
	if dir.length() > Tuning.IDLE_SPEED:
		target = dir.normalized() * Tuning.CAMERA.lookahead
	_lookahead = _lookahead.lerp(target, clampf(1.0 - exp(-Tuning.CAMERA.lookahead_ease * delta), 0.0, 1.0))
	offset = _lookahead + _shake_offset()

func _update_zoom(delta: float) -> void:
	var mult := Tuning.CAMERA.zoom_sprint if _player.is_sprinting() else 1.0
	var target := _base_zoom * mult
	if _punch > 0.0:
		_punch -= delta
		target *= 1.0 - Tuning.CAMERA.zoom_punch * (_punch / Tuning.CAMERA.zoom_punch_time)
	var z := zoom.x
	z = lerpf(z, target, clampf(1.0 - exp(-Tuning.CAMERA.zoom_ease * delta), 0.0, 1.0))
	zoom = Vector2(z, z)

func _update_shake(delta: float) -> void:
	_shake_amount = move_toward(_shake_amount, 0.0, Tuning.CAMERA.shake_decay * _shake_amount * delta + 0.5 * delta)
	if _shake_amount < 0.01:
		_shake_amount = 0.0

func _shake_offset() -> Vector2:
	if _shake_amount <= 0.0:
		return Vector2.ZERO
	return Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_amount

func shake(amount: float) -> void:
	_shake_amount = maxf(_shake_amount, amount)

func zoom_punch() -> void:
	_punch = Tuning.CAMERA.zoom_punch_time
