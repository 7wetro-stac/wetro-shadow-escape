class_name LandingHandler
extends RefCounted

const AIR_STATES := [&"jump", &"fall", &"front_flip", &"air_backflip", &"spin_dive", &"dive", &"wall_slide", &"wall_run", &"vault"]
const DIVE_STATES := [&"dive", &"spin_dive"]
const FLIP_STATES := [&"front_flip", &"air_backflip", &"spin_dive", &"backflip_turn"]
const GROUND_RETURN := [&"idle", &"run", &"sprint", &"skid", &"land", &"crouch_charge", &"stun", &"roll", &"stand_up"]

static func handle(player: Stickman, pre_vy: float) -> void:
	var key := player.machine.current_name
	if not player.is_on_floor():
		_air_transitions(player, key)
		return
	player.coyote = Tuning.COYOTE_TIME
	if key in DIVE_STATES:
		_to_dive_land(player)
		return
	if key in AIR_STATES:
		_evaluate_landing(player, key, maxf(pre_vy, 0.0))

func _to_dive_land(player: Stickman) -> void:
	player.machine.change(&"dive_land")
	player.register_trick(&"dive_roll")
	player.punch_camera()
	player.shake_camera(Tuning.CAMERA.shake_heavy)
	SlowMo.trigger()
	player.reset_spin_trick()

func _air_transitions(player: Stickman, key: StringName) -> void:
	if key in GROUND_RETURN:
		player.machine.change(&"jump" if player.velocity.y < 0.0 else &"fall")
	elif key == &"jump" and player.velocity.y >= 0.0:
		player.machine.change(&"fall")

func _evaluate_landing(player: Stickman, key: StringName, fall_speed: float) -> void:
	var orient := LandingEval.orientation(player.flip_angle)
	player.flip_angle = 0.0
	player.reset_spin_trick()
	if orient == LandingEval.UPRIGHT:
		_land_clean(player, key, fall_speed)
		return
	if fall_speed > Tuning.LAND.roll_prevent_stun:
		player.machine.change(&"roll")
		player.register_trick(&"roll")
		return
	player.machine.change(&"stun")

func _land_clean(player: Stickman, key: StringName, fall_speed: float) -> void:
	player.machine.change(&"land")
	player.shake_camera(clampf(fall_speed / 1500.0, 0.0, Tuning.CAMERA.shake_heavy))
	if fall_speed > Tuning.LAND.high_fall:
		player.punch_camera()
	if key in FLIP_STATES:
		player.register_trick(key)
		player.score_keeper.register_perfect_landing(player.trick_clock)
		player.punch_camera()
		SlowMo.trigger()
