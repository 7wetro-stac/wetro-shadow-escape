class_name Stickman
extends CharacterBody2D

@export var joystick_path: NodePath = ^"../UI/Joystick"

var joystick: VirtualJoystick
var machine: StateMachine
var joystick_vec := Vector2.ZERO
var input_dir := 0.0
var input_strength := 0.0
var facing := 1
var speed_ramp := 0.0
var coyote := 0.0
var jump_buffer := 0.0
var jump_armed := true
var jump_was_up := false
var charge := 0.0
var flip_angle := 0.0
var hero_pose := false
var state_name: StringName = &"idle"

var _spawn := Vector2.ZERO


func _ready() -> void:
	_spawn = global_position
	joystick = get_node_or_null(joystick_path) as VirtualJoystick
	floor_snap_length = Tuning.FLOOR_SNAP_LENGTH
	floor_stop_on_slope = true
	floor_max_angle = deg_to_rad(46.0)
	safe_margin = Tuning.SAFE_MARGIN
	slide_on_ceiling = true
	machine = StateMachine.new()
	add_child(machine)
	machine.setup(self)
	state_name = machine.current_name


func _physics_process(delta: float) -> void:
	_read_input()
	_tick_timers(delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + Tuning.GRAVITY * delta, Tuning.MAX_FALL_SPEED)
	machine.physics_update(delta)
	_try_jump()
	move_and_slide()
	_post_move()
	_decay_timers(delta)
	state_name = machine.current_name
	if global_position.y > Tuning.RESPAWN_Y:
		global_position = _spawn
		velocity = Vector2.ZERO
		machine.change(&"idle")
		state_name = machine.current_name


func _read_input() -> void:
	joystick_vec = joystick.value if is_instance_valid(joystick) else Vector2.ZERO
	input_strength = clampf(absf(joystick_vec.x), 0.0, 1.0)
	input_dir = signf(joystick_vec.x) if input_strength > Tuning.INPUT_DEADZONE else 0.0
	var up := joystick_vec.y < Tuning.JUMP_UP_THRESHOLD
	if joystick_vec.length() < Tuning.JUMP_NEUTRAL_THRESHOLD:
		jump_armed = true
	if up and not jump_was_up and jump_armed:
		jump_buffer = Tuning.JUMP_BUFFER_TIME
		jump_armed = false
	jump_was_up = up


func _tick_timers(delta: float) -> void:
	if input_strength > Tuning.EDGE_THRESHOLD:
		speed_ramp = minf(speed_ramp + delta / Tuning.RAMP_TIME, 1.0)
	else:
		speed_ramp = maxf(speed_ramp - delta / Tuning.RAMP_TIME * 1.6, 0.0)


func _decay_timers(delta: float) -> void:
	if not is_on_floor():
		coyote = maxf(coyote - delta, 0.0)
	jump_buffer = maxf(jump_buffer - delta, 0.0)


func _try_jump() -> void:
	if jump_buffer <= 0.0 or coyote <= 0.0 or not machine.can_jump():
		return
	velocity.y = Tuning.JUMP_VELOCITY
	jump_buffer = 0.0
	coyote = 0.0
	machine.change(&"jump")


func do_charged_jump(power: float) -> void:
	velocity.y = Tuning.JUMP_VELOCITY * lerpf(1.0, Tuning.CHARGE_JUMP_MULT, power)
	jump_buffer = 0.0
	coyote = 0.0
	jump_armed = false
	charge = 0.0
	machine.change(&"jump")


func _post_move() -> void:
	if is_on_ceiling() and velocity.y < 0.0:
		velocity.y = 0.0
	var state_key := machine.current_name
	if is_on_floor():
		coyote = Tuning.COYOTE_TIME
		if state_key == &"jump" or state_key == &"fall":
			machine.change(&"land")
	elif state_key in [&"idle", &"run", &"sprint", &"skid", &"land", &"crouch_charge"]:
		machine.change(&"jump" if velocity.y < 0.0 else &"fall")
	elif state_key == &"jump" and velocity.y >= 0.0:
		machine.change(&"fall")


func desired_speed() -> float:
	if speed_ramp < Tuning.RUN_RAMP:
		return lerpf(Tuning.WALK_SPEED, Tuning.RUN_SPEED, speed_ramp / Tuning.RUN_RAMP)
	var t := (speed_ramp - Tuning.RUN_RAMP) / (1.0 - Tuning.RUN_RAMP)
	return lerpf(Tuning.RUN_SPEED, Tuning.SPRINT_SPEED, t)


func move_ground(delta: float, speed_scale := 1.0) -> void:
	var target := desired_speed() * clampf(input_strength / Tuning.EDGE_THRESHOLD, 0.3, 1.0) * speed_scale
	velocity.x = move_toward(velocity.x, input_dir * target, Tuning.GROUND_ACCEL * delta)


func move_air(delta: float) -> void:
	if input_dir != 0.0:
		var target := maxf(absf(velocity.x), Tuning.RUN_SPEED)
		velocity.x = move_toward(velocity.x, input_dir * target, Tuning.AIR_ACCEL * delta)


func decelerate(delta: float, rate: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, rate * delta)


func next_ground_state() -> StringName:
	if joystick_vec.y > Tuning.CROUCH_DOWN_THRESHOLD:
		return &"crouch_charge"
	if input_dir != 0.0:
		return &"sprint" if speed_ramp > Tuning.SPRINT_RAMP else &"run"
	if absf(velocity.x) > Tuning.SKID_MIN_SPEED:
		return &"skid"
	return &"idle"
