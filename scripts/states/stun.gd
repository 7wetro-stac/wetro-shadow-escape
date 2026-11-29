extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = Tuning.ACROBAT.stun_time
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	timer -= delta
	player.decelerate(delta, Tuning.LAND_FRICTION)
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if timer <= 0.0:
		machine.change(player.next_ground_state())

func can_jump() -> bool:
	return false
