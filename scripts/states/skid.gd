extends PlayerState

var timer: float = 0.0

func enter(_previous: StringName) -> void:
	timer = 0.0

func physics_update(delta: float) -> void:
	timer += delta
	player.decelerate(delta, Tuning.SKID_FRICTION)
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	if player.input_dir != 0.0:
		if int(player.input_dir) != player.facing and absf(player.velocity.x) > Tuning.BACKFLIP_MIN_SPEED:
			machine.change(&"backflip_turn")
			return
		player.facing = int(player.input_dir)
		machine.change(&"sprint" if player.speed_ramp > Tuning.SPRINT_RAMP and player.stamina > Tuning.STAMINA.sprint_min else &"run")
		return
	if absf(player.velocity.x) < Tuning.IDLE_SPEED or timer > Tuning.SKID_MAX_TIME:
		machine.change(&"idle")

func can_jump() -> bool:
	return true
