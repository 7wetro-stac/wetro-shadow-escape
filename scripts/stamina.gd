class_name Stamina
extends RefCounted

static func tick(player: CharacterBody2D, delta: float) -> void:
	var key: StringName = player.get("state_name")
	var draining := key == &"sprint"
	var climbing := key in [&"hanging", &"pull_up", &"wall_slide", &"wall_run"]
	var stamina := float(player.get("stamina"))
	if draining and stamina > 0.0:
		stamina = maxf(stamina - Tuning.STAMINA.sprint_drain * delta, 0.0)
	elif climbing:
		stamina = maxf(stamina - Tuning.STAMINA.climb_drain * delta, 0.0)
	else:
		stamina = minf(stamina + Tuning.STAMINA.regen * delta, Tuning.STAMINA.max)
	player.set("stamina", stamina)
