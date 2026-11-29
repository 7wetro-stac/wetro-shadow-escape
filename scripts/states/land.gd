extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = Tuning.LAND_TIME
	player.flip_angle = 0.0
	player.hero_pose = false

func physics_update(delta: float) -> void:
	timer -= delta
	if player.input_dir == 0.0:
		player.decelerate(delta, Tuning.LAND_FRICTION)
	elif signf(player.velocity.x) == player.input_dir or absf(player.velocity.x) < Tuning.IDLE_SPEED:
		player.facing = int(player.input_dir)
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if timer <= 0.0:
		machine.change(player.next_ground_state())

func can_jump() -> bool:
	return true
