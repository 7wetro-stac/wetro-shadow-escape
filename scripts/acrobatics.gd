class_name Acrobatics
extends RefCounted

static func on_right_flick(player: Stickman, direction: Vector2, speed: float) -> void:
	if direction.length() < Tuning.FLICK.dir_min:
		return
	var key := player.machine.current_name
	if player.is_on_floor():
		return
	var forward := direction.x * float(player.facing) > Tuning.FLICK.dir_min
	var backward := direction.x * float(player.facing) < -Tuning.FLICK.dir_min
	var down := direction.y > Tuning.FLICK.down
	if key == &"dive":
		if down and not player.spin_used_this_jump:
			player.spin_used_this_jump = true
			player.machine.change(&"spin_dive")
		return
	if key != &"jump" and key != &"fall" and key != &"front_flip" and key != &"air_backflip":
		return
	if forward and speed >= Tuning.FLICK.dive_min:
		player.machine.change(&"dive")
	elif forward and can_add_rotation(player, Tuning.ACROBAT.flip_time):
		player.rotations_used += 1
		player.machine.change(&"front_flip")
	elif backward and can_add_rotation(player, Tuning.ACROBAT.flip_time):
		player.rotations_used += 1
		player.machine.change(&"air_backflip")

static func can_add_rotation(player: Stickman, rot_time: float) -> bool:
	if player.is_on_floor():
		return false
	if player.rotations_used >= Tuning.ACROBAT.max_rotations:
		return false
	return LandingEval.estimated_air_time(player) >= rot_time + Tuning.ACROBAT.air_margin
