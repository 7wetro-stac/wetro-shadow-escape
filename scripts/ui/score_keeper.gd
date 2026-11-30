class_name ScoreKeeper
extends RefCounted

signal trick_registered(trick: StringName, points: int, combo: int)
signal perfect_landing(points: int)

var score: int = 0
var combo: int = 0
var _last_time: float = -1000.0
var _repeats: Dictionary = {}

func register_trick(trick: StringName, now: float, base: int = Tuning.SCORE.base) -> int:
	if now - _last_time > Tuning.SCORE.window:
		combo = 0
		_repeats.clear()
	var seen := int(_repeats.get(trick, 0))
	var factor := powf(Tuning.SCORE.decay, mini(seen, Tuning.SCORE.cap))
	var points := maxi(1, int(round(float(base) * factor)) * (1 + combo))
	score += points
	combo += 1
	_repeats[trick] = seen + 1
	_last_time = now
	trick_registered.emit(trick, points, combo)
	return points

func register_perfect_landing(now: float) -> int:
	var points := register_trick(&"perfect_landing", now, Tuning.SCORE.perfect)
	perfect_landing.emit(points)
	return points

func reset_combo() -> void:
	combo = 0
