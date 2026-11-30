extends PlayerState

var elapsed: float = 0.0
var rotation_dir: int = 1

func enter(_previous: StringName) -> void:
	elapsed = 0.0
	rotation_dir = -player.facing
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	elapsed += delta
	player.move_air(delta)
	var total := maxi(player.rotations_used, 1)
	var dur := Tuning.ACROBAT.flip_time * float(total)
	var progress := clampf(elapsed / dur, 0.0, 1.0)
	player.flip_angle = float(rotation_dir) * TAU * float(total) * progress
	if progress >= 1.0:
		player.flip_angle = 0.0
		machine.change(&"fall")

func can_jump() -> bool:
	return false
