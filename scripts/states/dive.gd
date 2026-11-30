extends PlayerState

func enter(_previous: StringName) -> void:
	player.flip_angle = 0.0
	if player.velocity.x == 0.0:
		player.velocity.x = float(player.facing) * 40.0

func physics_update(delta: float) -> void:
	player.move_air(delta)
	if player.is_on_wall() and player.velocity.y > 0.0:
		player.velocity.y = Tuning.WALL.slide_speed * 0.5

func can_jump() -> bool:
	return false
