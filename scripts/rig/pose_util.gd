class_name PoseUtil
extends RefCounted

const POINT_KEYS := ["hip", "neck", "head", "foot_a", "foot_b", "knee_a", "knee_b"]

static func solve_legs(pose: Dictionary) -> void:
	pose.knee_a = ik(pose.hip, pose.foot_a, bend(pose.hip, pose.foot_a))
	pose.knee_b = ik(pose.hip, pose.foot_b, bend(pose.hip, pose.foot_b))

static func bend(hip: Vector2, foot: Vector2) -> float:
	var dx := foot.x - hip.x
	return -signf(dx) if absf(dx) >= 0.5 else -1.0

static func ik(hip: Vector2, target: Vector2, bend_dir: float) -> Vector2:
	var offset := target - hip
	var d := clampf(offset.length(), absf(Tuning.THIGH - Tuning.SHIN) + 0.01, Tuning.THIGH + Tuning.SHIN - 0.01)
	var cos_angle := clampf((Tuning.THIGH * Tuning.THIGH + d * d - Tuning.SHIN * Tuning.SHIN) / (2.0 * Tuning.THIGH * d), -1.0, 1.0)
	return hip + Vector2.from_angle(offset.angle() + bend_dir * acos(cos_angle)) * Tuning.THIGH

static func mirror(pose: Dictionary) -> void:
	for key in POINT_KEYS:
		var p: Vector2 = pose[key]
		pose[key] = Vector2(-p.x, p.y)
	pose.arm_a_upper = PI - pose.arm_a_upper
	pose.arm_a_lower = PI - pose.arm_a_lower
	pose.arm_b_upper = PI - pose.arm_b_upper
	pose.arm_b_lower = PI - pose.arm_b_lower
	var eye: Vector2 = pose.eye
	pose.eye = Vector2(-eye.x, eye.y)

static func clamp_pose(pose: Dictionary) -> void:
	for key in POINT_KEYS:
		var p: Vector2 = pose[key]
		p.y = clampf(p.y, Tuning.DRAW_MIN_Y, Tuning.DRAW_MAX_Y)
		pose[key] = p
