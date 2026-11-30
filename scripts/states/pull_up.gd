extends PlayerState

var timer: float = 0.0
var start_pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO

func enter(_previous: StringName) -> void:
	timer = 0.0
	player.velocity = Vector2.ZERO
	start_pos = player.global_position
	var out := float(player.wall_dir) * (Tuning.SCALE.capsule_radius + Tuning.SAFE_MARGIN + 1.0)
	target_pos = player.ledge_point_global + Vector2(out, -Tuning.SCALE.capsule_stand)
	player.jump_buffer = 0.0

func physics_update(delta: float) -> void:
	timer += delta
	var progress := clampf(timer / Tuning.LEDGE.pull_time, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	player.global_position = start_pos.lerp(target_pos, eased)
	player.velocity = Vector2.ZERO
	if progress >= 1.0:
		machine.change(&"idle")

func can_jump() -> bool:
	return false
