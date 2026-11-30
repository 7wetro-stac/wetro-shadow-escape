extends PlayerState

func enter(_previous: StringName) -> void:
	player.velocity = Vector2.ZERO
	player.flip_angle = 0.0
	player.facing = int(-player.wall_dir) if player.wall_dir != 0 else player.facing

func physics_update(delta: float) -> void:
	player.velocity = Vector2.ZERO
	var up := player.joystick_vec.y < Tuning.JUMP_UP_THRESHOLD
	var down := player.joystick_vec.y > Tuning.CROUCH_DOWN_THRESHOLD
	if up or player.jump_buffer > 0.0:
		machine.change(&"pull_up")
		return
	if down:
		machine.change(&"fall")
		player.velocity = Vector2(0.0, 60.0)

func can_jump() -> bool:
	return false
