extends PlayerState

var timer: float = 0.0
var hero_timer: float = 0.0
var landed: bool = false
var target_facing: int = 1
var start_y: float = 0.0


func enter(_previous: StringName) -> void:
	timer = 0.0
	hero_timer = 0.0
	landed = false
	target_facing = -player.facing
	start_y = player.global_position.y
	player.flip_angle = 0.0
	player.hero_pose = false
	player.velocity.y = Tuning.BACKFLIP_HOP
	player.velocity.x *= 0.35
	player.jump_buffer = 0.0
	player.coyote = 0.0


func physics_update(delta: float) -> void:
	timer += delta
	if not landed:
		var progress := clampf(timer / Tuning.BACKFLIP_TIME, 0.0, 1.0)
		player.flip_angle = target_facing * TAU * progress if progress < 1.0 else 0.0
		player.velocity.x = move_toward(player.velocity.x, 0.0, Tuning.BACKFLIP_DRAG * delta)
		if player.is_on_floor() and timer > 0.05:
			landed = true
			player.facing = target_facing
			player.flip_angle = 0.0
			player.velocity = Vector2.ZERO
			player.hero_pose = true
			hero_timer = Tuning.HERO_POSE_TIME
			player.register_trick(&"backflip_turn")
			player.punch_camera()
			return
		if player.global_position.y > start_y + 10.0:
			machine.change(&"fall")
		return
	if not player.is_on_floor():
		machine.change(&"fall")
		return
	player.velocity.x = 0.0
	hero_timer -= delta
	if hero_timer <= 0.0:
		player.hero_pose = false
		machine.change(player.next_ground_state())


func can_jump() -> bool:
	return false
