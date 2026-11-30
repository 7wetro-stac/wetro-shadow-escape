extends PlayerState


func enter(_previous: StringName) -> void:
	player.flip_angle = 0.0
	player.hero_pose = false


func physics_update(delta: float) -> void:
	player.move_air(delta)
	if player.is_on_floor():
		machine.change(&"land")
		return
	if player.velocity.y >= 0.0:
		machine.change(&"fall")


func can_jump() -> bool:
	return false
