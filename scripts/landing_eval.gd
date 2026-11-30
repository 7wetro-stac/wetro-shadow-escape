class_name LandingEval
extends RefCounted

const UPRIGHT := &"upright"
const BACK := &"back"
const HEAD := &"head"

static func normalized_angle(angle: float) -> float:
	var a := fmod(angle, TAU)
	if a > PI:
		a -= TAU
	if a < -PI:
		a += TAU
	return a

static func orientation(angle: float) -> StringName:
	var a := absf(normalized_angle(angle))
	if a < Tuning.LAND.upright_tol:
		return UPRIGHT
	if absf(a - PI) < Tuning.LAND.back_tol:
		return BACK
	return HEAD

static func estimated_air_time(player: CharacterBody2D) -> float:
	var vy := player.velocity.y
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(player.global_position, player.global_position + Vector2(0.0, Tuning.MAX_FALL_SPEED), 1, [player.get_rid()])
	var hit := space.intersect_ray(query)
	var dist := Tuning.MAX_FALL_SPEED
	if not hit.is_empty():
		dist = maxf((hit["position"].y - player.global_position.y), 0.0)
	if dist <= 0.0:
		return 0.0
	var g := Tuning.GRAVITY
	var disc := vy * vy + 2.0 * g * dist
	if disc < 0.0:
		disc = 0.0
	return (-vy + sqrt(disc)) / g
