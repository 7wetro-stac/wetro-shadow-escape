extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = Tuning.LAND.roll_time
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	timer -= delta
	player.velocity.x = move_toward(player.velocity.x, 0.0, Tuning.LAND.slide * delta)
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if timer <= 0.0:
		machine.change(&"stand_up")

func can_jump() -> bool:
	return true
