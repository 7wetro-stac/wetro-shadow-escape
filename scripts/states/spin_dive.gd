extends PlayerState

var elapsed: float = 0.0
var rotation_dir: int = 1

func enter(_previous: StringName) -> void:
	elapsed = 0.0
	rotation_dir = player.facing
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	elapsed += delta
	player.move_air(delta)
	var progress := clampf(elapsed / Tuning.ACROBAT.spin_time, 0.0, 1.0)
	player.flip_angle = float(rotation_dir) * TAU * progress
	if progress >= 1.0:
		player.flip_angle = 0.0
		player.register_trick(&"spin_dive")
		player.punch_camera()
		machine.change(&"dive")

func can_jump() -> bool:
	return false
