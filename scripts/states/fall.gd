extends PlayerState


func physics_update(delta: float) -> void:
	player.move_air(delta)
	if player.is_on_floor():
		machine.change(&"land")


func can_jump() -> bool:
	return true
