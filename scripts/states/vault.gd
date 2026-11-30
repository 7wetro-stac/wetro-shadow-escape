extends PlayerState

var timer: float = 0.0
var speed: float = 0.0

func enter(_previous: StringName) -> void:
	timer = 0.0
	speed = absf(player.velocity.x)
	player.velocity.y = Tuning.VAULT.hop
	player.velocity.x = float(player.facing) * maxf(speed, Tuning.VAULT.min_speed)
	player.flip_angle = 0.0

func physics_update(delta: float) -> void:
	timer += delta
	player.velocity.x = float(player.facing) * speed
	if timer >= Tuning.VAULT.time * 0.5 and player.velocity.y < 0.0:
		player.velocity.y = minf(player.velocity.y, 40.0)
	if player.is_on_floor() and timer > 0.05:
		machine.change(&"land")
		return
	if timer >= Tuning.VAULT.time:
		if player.is_on_floor():
			machine.change(&"land")
		else:
			machine.change(&"fall")

func can_jump() -> bool:
	return false
