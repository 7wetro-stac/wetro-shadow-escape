extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = maxf(Tuning.LAND.recover_time - Tuning.LAND.roll_time - Tuning.LAND.stand_time, 0.02)
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	timer -= delta
	player.decelerate(delta, Tuning.LAND.slide * 2.0)
	if timer <= 0.0:
		machine.change(&"roll")

func can_jump() -> bool:
	return false
