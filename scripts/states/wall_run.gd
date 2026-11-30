extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = 0.0
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	timer += delta
	var wall_dir := player.wall_dir
	if player.is_on_wall():
		player.velocity.y = -Tuning.WALL.run_speed
		player.velocity.x = float(wall_dir) * -10.0
	if player.jump_buffer > 0.0 or player.joystick_vec.y < Tuning.JUMP_UP_THRESHOLD:
		var away := -wall_dir if wall_dir != 0 else -player.facing
		player.velocity = Vector2(float(away) * Tuning.WALL.jump_x, Tuning.WALL.jump_y)
		player.facing = int(away)
		player.jump_buffer = 0.0
		player.coyote = 0.0
		machine.change(&"jump")
		player.register_trick(&"wall_jump")
		return
	if player.is_on_floor():
		machine.change(&"land")
		return
	if timer >= Tuning.WALL.run_time or not player.is_on_wall():
		machine.change(&"fall")

func can_jump() -> bool:
	return true
