extends PlayerState

func enter(_previous: StringName) -> void:
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	var wall_dir := player.wall_dir
	if wall_dir == 0:
		wall_dir = int(signf(-player.get_wall_normal().x)) if player.is_on_wall() else 0
	player.wall_dir = wall_dir
	if player.jump_buffer > 0.0 or player.joystick_vec.y < Tuning.JUMP_UP_THRESHOLD:
		var away := -wall_dir if wall_dir != 0 else -player.facing
		player.velocity = Vector2(float(away) * Tuning.WALL.jump_x, Tuning.WALL.jump_y)
		player.facing = int(away)
		player.jump_buffer = 0.0
		player.coyote = 0.0
		player.machine.change(&"jump")
		player.register_trick(&"wall_jump")
		return
	if player.is_on_floor():
		machine.change(&"land")
		return
	if not player.is_on_wall():
		machine.change(&"fall")
		return
	if player.velocity.y > Tuning.WALL.slide_speed:
		player.velocity.y = Tuning.WALL.slide_speed

func can_jump() -> bool:
	return true
