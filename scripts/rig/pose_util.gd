class_name PoseUtil
extends RefCounted

const POINT_KEYS := ["hip", "neck", "head", "foot_a", "foot_b", "knee_a", "knee_b", "shoulder_a", "shoulder_b", "elbow_a", "elbow_b", "hand_a", "hand_b", "eye"]

static func solve_legs(pose: Dictionary) -> void:
	pose.knee_a = ik(pose.hip, pose.foot_a, bend(pose.hip, pose.foot_a), Tuning.THIGH, Tuning.SHIN)
	pose.knee_b = ik(pose.hip, pose.foot_b, bend(pose.hip, pose.foot_b), Tuning.THIGH, Tuning.SHIN)

static func bend(hip: Vector2, foot: Vector2) -> float:
	var dx := foot.x - hip.x
	return -signf(dx) if absf(dx) >= 0.5 else -1.0

static func ik(a: Vector2, target: Vector2, bend_dir: float, len_a: float, len_b: float) -> Vector2:
	var offset := target - a
	var d := clampf(offset.length(), absf(len_a - len_b) + 0.01, len_a + len_b - 0.01)
	var cos_angle := clampf((len_a * len_a + d * d - len_b * len_b) / (2.0 * len_a * d), -1.0, 1.0)
	return a + Vector2.from_angle(offset.angle() + bend_dir * acos(cos_angle)) * len_a

static func arm_ik(shoulder: Vector2, target: Vector2, bend_dir: float) -> Vector2:
	return ik(shoulder, target, bend_dir, Tuning.UPPER_ARM, Tuning.FOREARM)

static func mirror(pose: Dictionary) -> void:
	for key in POINT_KEYS:
		var p: Vector2 = pose[key]
		pose[key] = Vector2(-p.x, p.y)

static func clamp_pose(pose: Dictionary) -> void:
	for key in POINT_KEYS:
		if key == "eye":
			continue
		var p: Vector2 = pose[key]
		p.y = clampf(p.y, Tuning.DRAW_MIN_Y, Tuning.DRAW_MAX_Y)
		pose[key] = p

static func smooth(current: Vector2, target: Vector2, dt: float, rate: float) -> Vector2:
	var t := clampf(1.0 - exp(-rate * dt), 0.0, 1.0)
	return current.lerp(target, t)
