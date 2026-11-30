extends Node

var _timer: float = 0.0

func _process(delta: float) -> void:
	if _timer <= 0.0:
		return
	_timer -= delta / Engine.time_scale
	if _timer <= 0.0:
		Engine.time_scale = 1.0

func trigger(time: float = Tuning.SLOWMO.time, scale: float = Tuning.SLOWMO.scale) -> void:
	_timer = time
	Engine.time_scale = scale
