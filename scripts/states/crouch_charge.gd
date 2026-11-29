extends PlayerState


func enter(_previous: StringName) -> void:
	player.charge = 0.0
	player.flip_angle = 0.0
	player.hero_pose = false


func exit() -> void:
	player.charge = 0.0


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	player.charge = minf(player.charge + delta / Tuning.CHARGE_TIME, 1.0)
	if player.input_dir != 0.0:
		player.facing = int(player.input_dir)
	player.move_ground(delta, Tuning.CHARGE_MOVE_SCALE)
	if player.joystick_vec.y < Tuning.CROUCH_RELEASE_THRESHOLD:
		player.do_charged_jump(player.charge)


func can_jump() -> bool:
	return false
