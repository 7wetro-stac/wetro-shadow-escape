extends PlayerState

func enter(_previous: StringName) -> void:
	player.flip_angle = 0.0
	player.hero_pose = false

func physics_update(delta: float) -> void:
	player.decelerate(delta, Tuning.IDLE_FRICTION)
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if player.joystick_vec.y > Tuning.CROUCH_DOWN_THRESHOLD:
		machine.change(&"crouch_charge")
		return
	if player.input_dir != 0.0:
		player.facing = int(player.input_dir)
		machine.change(&"sprint" if player.speed_ramp > Tuning.SPRINT_RAMP and player.stamina > Tuning.STAMINA.sprint_min else &"run")

func can_jump() -> bool:
	return true
