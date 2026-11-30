class_name Stickman
extends MovementBase
@export var joystick_path: NodePath = ^"../UI/Joystick"
@export var joystick2_path: NodePath = ^"../UI/JoystickRight"
var joystick: VirtualJoystick
var joystick2: VirtualJoystick
var machine: StateMachine
var joystick2_vec: Vector2 = Vector2.ZERO
var coyote: float = 0.0
var jump_buffer: float = 0.0
var jump_armed: bool = true
var jump_was_up: bool = false
var charge: float = 0.0
var flip_angle: float = 0.0
var hero_pose: bool = false
var state_name: StringName = &"idle"
var stamina: float = Tuning.STAMINA.max
var ledge_point_global: Vector2 = Vector2.ZERO
var ledge_point_local: Vector2 = Vector2.ZERO
var wall_dir: int = 0
var spin_used_this_jump: bool = false
var rotations_used: int = 0
var air_time: float = 0.0
var score_keeper: ScoreKeeper = ScoreKeeper.new()
var trick_clock: float = 0.0
var _spawn: Vector2 = Vector2.ZERO
var _camera: PlayerCamera
var _flick_cooldown: float = 0.0
func _ready() -> void:
	_spawn = global_position
	joystick = get_node_or_null(joystick_path) as VirtualJoystick
	joystick2 = get_node_or_null(joystick2_path) as VirtualJoystick
	if is_instance_valid(joystick2):
		joystick2.flick.connect(_on_right_flick)
	floor_snap_length = Tuning.FLOOR_SNAP_LENGTH
	floor_stop_on_slope = true
	floor_max_angle = deg_to_rad(46.0)
	safe_margin = Tuning.SAFE_MARGIN
	slide_on_ceiling = true
	machine = StateMachine.new()
	add_child(machine)
	machine.setup(self)
	state_name = machine.current_name
	ledge_point_local = to_local(ledge_point_global)
	_camera = get_node_or_null("Camera2D") as PlayerCamera
func is_sprinting() -> bool:
	return state_name == &"sprint" and stamina > Tuning.STAMINA.sprint_min
func is_flipping() -> bool:
	return state_name in [&"front_flip", &"air_backflip", &"spin_dive", &"backflip_turn", &"dive", &"roll"]
func _physics_process(delta: float) -> void:
	trick_clock += delta
	_read_input()
	_tick_timers(delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + Tuning.GRAVITY * delta, Tuning.MAX_FALL_SPEED)
		air_time += delta
	else:
		air_time = 0.0
	_try_vault()
	machine.physics_update(delta)
	_try_jump()
	var pre_vy := velocity.y
	move_and_slide()
	_post_move(delta, pre_vy)
	_decay_timers(delta)
	Stamina.tick(self, delta)
	state_name = machine.current_name
	if global_position.y > Tuning.RESPAWN_Y:
		global_position = _spawn
		velocity = Vector2.ZERO
		machine.change(&"idle")
		state_name = machine.current_name
func _tick_timers(delta: float) -> void:
	if input_strength > Tuning.EDGE_THRESHOLD:
		speed_ramp = minf(speed_ramp + delta / Tuning.RAMP_TIME, 1.0)
	else:
		speed_ramp = maxf(speed_ramp - delta / Tuning.RAMP_TIME * 1.6, 0.0)
func _read_input() -> void:
	joystick_vec = joystick.value if is_instance_valid(joystick) else Vector2.ZERO
	joystick2_vec = joystick2.value if is_instance_valid(joystick2) else Vector2.ZERO
	input_strength = clampf(absf(joystick_vec.x), 0.0, 1.0)
	input_dir = signf(joystick_vec.x) if input_strength > Tuning.INPUT_DEADZONE else 0.0
	var up := joystick_vec.y < Tuning.JUMP_UP_THRESHOLD
	if joystick_vec.length() < Tuning.JUMP_NEUTRAL_THRESHOLD:
		jump_armed = true
	if up and not jump_was_up and jump_armed:
		jump_buffer = Tuning.JUMP_BUFFER_TIME
		jump_armed = false
	jump_was_up = up

func _decay_timers(delta: float) -> void:
	if not is_on_floor():
		coyote = maxf(coyote - delta, 0.0)
	jump_buffer = maxf(jump_buffer - delta, 0.0)
	_flick_cooldown = maxf(_flick_cooldown - delta, 0.0)

func _try_jump() -> void:
	if jump_buffer <= 0.0 or coyote <= 0.0 or not machine.can_jump():
		return
	velocity.y = Tuning.JUMP_VELOCITY
	jump_buffer = 0.0
	coyote = 0.0
	spin_used_this_jump = false
	rotations_used = 0
	flip_angle = 0.0
	machine.change(&"jump")

func do_charged_jump(power: float) -> void:
	velocity.y = Tuning.JUMP_VELOCITY * lerpf(1.0, Tuning.CHARGE_JUMP_MULT, power)
	jump_buffer = 0.0
	coyote = 0.0
	jump_armed = false
	charge = 0.0
	spin_used_this_jump = false
	rotations_used = 0
	flip_angle = 0.0
	machine.change(&"jump")

func _try_vault() -> void:
	if not is_on_floor() or machine.current_name in [&"vault", &"hanging", &"pull_up"]:
		return
	if ClimbProbe.check_vault(self, facing, absf(velocity.x))["ok"]:
		machine.change(&"vault")

func _post_move(_d: float, pre_vy: float) -> void:
	if is_on_ceiling() and velocity.y < 0.0:
		velocity.y = 0.0
	LandingHandler.handle(self, pre_vy)
	ClimbHandler.handle(self)

func _on_right_flick(direction: Vector2, speed: float) -> void:
	if _flick_cooldown > 0.0:
		return
	_flick_cooldown = Tuning.FLICK.cooldown
	Acrobatics.on_right_flick(self, direction, speed)

func register_trick(trick: StringName, base: int = Tuning.SCORE.base) -> int:
	return score_keeper.register_trick(trick, trick_clock, base)

func reset_spin_trick() -> void:
	spin_used_this_jump = false

func shake_camera(amount: float) -> void:
	if is_instance_valid(_camera):
		_camera.shake(amount)

func punch_camera() -> void:
	if is_instance_valid(_camera):
		_camera.zoom_punch()
