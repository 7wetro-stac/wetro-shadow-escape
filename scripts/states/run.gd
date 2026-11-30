extends PlayerState

func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if player.joystick_vec.y > Tuning.CROUCH_DOWN_THRESHOLD:
		machine.change(&"crouch_charge")
		return
	if player.input_dir == 0.0:
		if absf(player.velocity.x) > Tuning.SKID_MIN_SPEED:
			machine.change(&"skid")
		else:
			machine.change(&"idle")
		return
	if int(player.input_dir) != player.facing:
		if absf(player.velocity.x) > Tuning.BACKFLIP_MIN_SPEED:
			machine.change(&"backflip_turn")
			return
		player.facing = int(player.input_dir)
	player.move_ground(delta)
	if player.speed_ramp > Tuning.SPRINT_RAMP + Tuning.RAMP_HYSTERESIS and player.stamina > Tuning.STAMINA.sprint_min:
		machine.change(&"sprint")

func can_jump() -> bool:
	return true
