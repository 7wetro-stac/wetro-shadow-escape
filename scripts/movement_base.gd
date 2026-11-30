class_name MovementBase
extends CharacterBody2D

var joystick_vec: Vector2 = Vector2.ZERO
var input_dir: float = 0.0
var input_strength: float = 0.0
var facing: int = 1
var speed_ramp: float = 0.0

func move_ground(delta: float, speed_scale := 1.0) -> void:
	var target := desired_speed() * clampf(input_strength / Tuning.EDGE_THRESHOLD, 0.3, 1.0) * speed_scale
	velocity.x = move_toward(velocity.x, input_dir * target, Tuning.GROUND_ACCEL * delta)

func move_air(delta: float) -> void:
	if input_dir != 0.0:
		var target := maxf(absf(velocity.x), Tuning.RUN_SPEED)
		velocity.x = move_toward(velocity.x, input_dir * target, Tuning.AIR_ACCEL * delta)

func decelerate(delta: float, rate: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, rate * delta)

func desired_speed() -> float:
	if speed_ramp < Tuning.RUN_RAMP:
		return lerpf(Tuning.WALK_SPEED, Tuning.RUN_SPEED, speed_ramp / Tuning.RUN_RAMP)
	var t := (speed_ramp - Tuning.RUN_RAMP) / (1.0 - Tuning.RUN_RAMP)
	return lerpf(Tuning.RUN_SPEED, Tuning.SPRINT_SPEED, t)

func next_ground_state() -> StringName:
	if joystick_vec.y > Tuning.CROUCH_DOWN_THRESHOLD:
		return &"crouch_charge"
	if input_dir != 0.0:
		return &"sprint" if speed_ramp > Tuning.SPRINT_RAMP else &"run"
	if absf(velocity.x) > Tuning.SKID_MIN_SPEED:
		return &"skid"
	return &"idle"
