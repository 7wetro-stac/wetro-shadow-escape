class_name PoseStyles
extends RefCounted

static func base() -> Dictionary:
	var hip := Vector2(0.0, -Tuning.HIP_HEIGHT)
	var neck := hip + Vector2(0.0, -Tuning.TORSO)
	var head := neck + Vector2(0.0, -Tuning.HEAD_R - 2.0)
	return {
		"hip": hip, "neck": neck, "head": head, "knee_a": Vector2.ZERO, "knee_b": Vector2.ZERO,
		"foot_a": Vector2(-6.0, Tuning.FOOT_Y), "foot_b": Vector2(6.0, Tuning.FOOT_Y),
		"shoulder_a": neck + Vector2(-7.0, 1.0), "shoulder_b": neck + Vector2(7.0, 1.0),
		"elbow_a": Vector2.ZERO, "elbow_b": Vector2.ZERO, "hand_a": Vector2.ZERO, "hand_b": Vector2.ZERO,
		"eye": Vector2(2.0, -1.0), "ik": true
	}

static func idle(pose: Dictionary, time: float, glance: float) -> void:
	var breath := sin(time * Tuning.BREATH_SPEED) * 0.8
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + 2.0 + breath * 0.5)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + breath * 0.5)
	pose.head = pose.neck + Vector2(glance * 1.5, -Tuning.HEAD_R - 2.0)
	pose.foot_a = Vector2(-13.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(13.0, Tuning.FOOT_Y)
	_set_arm(pose, true, PI * 0.5 - 0.45 + breath * 0.04, PI * 0.5 - 0.45 + breath * 0.04 - 2.2)
	_set_arm(pose, false, PI * 0.5 - 0.35 - breath * 0.04, PI * 0.5 - 0.35 - breath * 0.04 - 2.4)
	pose.eye = Vector2(2.0 + glance * 2.5, -1.0)

static func run(pose: Dictionary, phase: float, ratio: float) -> void:
	var bob := sin(phase * 2.0) * 1.4 * ratio
	var lean := 2.0 + 3.5 * ratio
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + bob)
	var torso_dir := Vector2(lean * 0.7, -Tuning.TORSO)
	var twist := sin(phase) * 0.16 * (0.5 + ratio)
	pose.neck = pose.hip + torso_dir.rotated(twist)
	pose.head = pose.neck + Vector2(lean * 0.45, -Tuning.HEAD_R - 2.0)
	var stride := 5.0 + 11.0 * ratio
	var lift := 3.0 + 6.0 * ratio
	pose.foot_a = Vector2(cos(phase) * stride, Tuning.FOOT_Y - maxf(0.0, -sin(phase)) * lift)
	pose.foot_b = Vector2(cos(phase + PI) * stride, Tuning.FOOT_Y - maxf(0.0, -sin(phase + PI)) * lift)
	var amp := 0.5 + 0.45 * ratio
	_set_arm(pose, true, PI * 0.5 + cos(phase) * amp + twist, PI * 0.5 + cos(phase) * amp + twist - 0.9 - 0.3 * ratio)
	_set_arm(pose, false, PI * 0.5 - cos(phase) * amp + twist, PI * 0.5 - cos(phase) * amp + twist - 0.9 - 0.3 * ratio)

static func skid(pose: Dictionary) -> void:
	pose.hip = Vector2(-2.0, -Tuning.HIP_HEIGHT + 2.0)
	pose.neck = pose.hip + Vector2(-7.0, -Tuning.TORSO + 2.0)
	pose.head = pose.neck + Vector2(-4.0, -Tuning.HEAD_R - 2.0)
	pose.foot_a = Vector2(14.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(8.0, Tuning.FOOT_Y)
	_set_arm(pose, true, PI * 0.5 + 0.9, PI * 0.5 + 0.4)
	_set_arm(pose, false, PI * 0.5 - 1.0, PI * 0.5 - 1.6)
	pose.eye = Vector2(3.0, -1.0)

static func air(pose: Dictionary, rising: bool) -> void:
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT - 1.0)
	pose.neck = pose.hip + Vector2(2.0, -Tuning.TORSO + 1.0)
	pose.head = pose.neck + Vector2(1.0, -Tuning.HEAD_R - 2.0)
	if rising:
		pose.foot_a = Vector2(8.0, Tuning.FOOT_Y - 12.0)
		pose.foot_b = Vector2(-4.0, Tuning.FOOT_Y - 5.0)
		_set_arm(pose, true, PI * 0.5 + 0.8, PI * 0.5 - 0.4)
		_set_arm(pose, false, -0.4, -1.1)
	else:
		pose.foot_a = Vector2(6.0, Tuning.FOOT_Y - 2.0)
		pose.foot_b = Vector2(-9.0, Tuning.FOOT_Y - 8.0)
		_set_arm(pose, true, PI * 0.5 + 1.2, PI * 0.5 + 0.9)
		_set_arm(pose, false, PI * 0.5 - 1.2, PI * 0.5 - 1.5)

static func _set_arm(pose: Dictionary, a_side: bool, upper: float, lower: float) -> void:
	var shoulder := pose.neck + (Vector2(-7.0, 1.0) if a_side else Vector2(7.0, 1.0))
	var elbow := shoulder + Vector2.from_angle(upper) * Tuning.UPPER_ARM
	var hand := elbow + Vector2.from_angle(lower) * Tuning.FOREARM
	if a_side:
		pose.shoulder_a = shoulder
		pose.elbow_a = elbow
		pose.hand_a = hand
	else:
		pose.shoulder_b = shoulder
		pose.elbow_b = elbow
		pose.hand_b = hand

static func land(pose: Dictionary, impact: float) -> void:
	var squash := impact * Tuning.LAND_SQUASH
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + squash)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + squash * 0.4)
	pose.head = pose.neck + Vector2(0.0, -Tuning.HEAD_R - 2.0)
	var width := 10.0 + impact * 4.0
	pose.foot_a = Vector2(-width, Tuning.FOOT_Y)
	pose.foot_b = Vector2(width, Tuning.FOOT_Y)
	_set_arm(pose, true, PI * 0.5 + 1.0, PI * 0.5 + 0.4)
	_set_arm(pose, false, PI * 0.5 - 1.0, PI * 0.5 - 1.6)

static func stun(pose: Dictionary) -> void:
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + 4.0)
	pose.neck = pose.hip + Vector2(3.0, -Tuning.TORSO + 3.0)
	pose.head = pose.neck + Vector2(5.0, -Tuning.HEAD_R)
	pose.foot_a = Vector2(-9.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(11.0, Tuning.FOOT_Y)
	_set_arm(pose, true, PI * 0.5 + 1.3, PI * 0.5 + 1.9)
	_set_arm(pose, false, PI * 0.5 - 1.3, PI * 0.5 - 1.9)

static func crouch(pose: Dictionary, charge: float) -> void:
	var crouch_amt := 10.0 + charge * 4.0
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + crouch_amt)
	pose.neck = pose.hip + Vector2(3.0 + charge * 3.0, -Tuning.TORSO + crouch_amt * 0.3)
	pose.head = pose.neck + Vector2(2.0, -Tuning.HEAD_R - 2.0)
	var width := 11.0 + charge * 2.0
	pose.foot_a = Vector2(-width, Tuning.FOOT_Y)
	pose.foot_b = Vector2(width, Tuning.FOOT_Y)
	_set_arm(pose, true, PI * 0.5 + 1.1 + charge * 0.2, PI * 0.5 + 0.7 + charge * 0.2)
	_set_arm(pose, false, PI * 0.5 + 0.9 + charge * 0.2, PI * 0.5 + 0.4 + charge * 0.2)

static func dive_land(pose: Dictionary) -> void:
	pose.ik = false
	var center := Tuning.BODY_CENTER + Vector2(0.0, 8.0)
	pose.hip = center + Vector2(8.0, 0.0)
	pose.neck = center + Vector2(-6.0, -3.0)
	pose.head = center + Vector2(-12.0, -4.0)
	pose.knee_a = center + Vector2(6.0, -9.0)
	pose.knee_b = center + Vector2(10.0, 7.0)
	pose.foot_a = center + Vector2(10.0, -11.0)
	pose.foot_b = center + Vector2(12.0, 9.0)
	pose.shoulder_a = center + Vector2(-8.0, -4.0)
	pose.shoulder_b = center + Vector2(-8.0, 4.0)
	pose.elbow_a = center + Vector2(-12.0, 1.0)
	pose.elbow_b = center + Vector2(-12.0, 3.0)
	pose.hand_a = center + Vector2(-17.0, 1.0)
	pose.hand_b = center + Vector2(-17.0, 3.0)
	pose.hand_a = Vector2(pose.hand_a.x, minf(pose.hand_a.y, -1.0))
	pose.hand_b = Vector2(pose.hand_b.x, minf(pose.hand_b.y, -1.0))
	pose.eye = Vector2(-1.0, -1.0)
