class_name StickmanPose
extends RefCounted

static func build(player, state: StringName, time: float, phase: float, glance: float, impact: float) -> Dictionary:
	var pose := _base()
	var ratio := clampf(absf(player.velocity.x) / Tuning.SPRINT_SPEED, 0.0, 1.0)
	match state:
		&"idle":
			_idle(pose, time, glance)
		&"run", &"sprint":
			_run(pose, phase, ratio)
		&"skid":
			_skid(pose)
		&"jump":
			_air(pose, true)
		&"fall":
			_air(pose, false)
		&"land":
			_land(pose, impact)
		&"crouch_charge":
			_crouch(pose, player.charge)
		&"backflip_turn":
			FlipPose.apply(pose, player.flip_angle, player.hero_pose)
	if pose.ik:
		PoseUtil.solve_legs(pose)
	if player.facing < 0 and not (state == &"backflip_turn" and not player.hero_pose):
		PoseUtil.mirror(pose)
	PoseUtil.clamp_pose(pose)
	return pose


static func _base() -> Dictionary:
	var hip := Vector2(0.0, -Tuning.HIP_HEIGHT)
	var neck := hip + Vector2(0.0, -Tuning.TORSO)
	var head := neck + Vector2(0.0, -Tuning.HEAD_R - 2.0)
	return {
		"hip": hip,
		"neck": neck,
		"head": head,
		"foot_a": Vector2(-6.0, Tuning.FOOT_Y),
		"foot_b": Vector2(6.0, Tuning.FOOT_Y),
		"knee_a": Vector2.ZERO,
		"knee_b": Vector2.ZERO,
		"arm_a_upper": PI * 0.5 - 0.35,
		"arm_a_lower": PI * 0.5 - 0.35 - 2.4,
		"arm_b_upper": PI * 0.5 - 0.2,
		"arm_b_lower": PI * 0.5 - 0.2 - 2.55,
		"eye": Vector2(2.0, -1.0),
		"ik": true
	}


static func _idle(pose: Dictionary, time: float, glance: float) -> void:
	var breath := sin(time * Tuning.BREATH_SPEED) * 0.8
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + 2.0 + breath * 0.5)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + breath * 0.5)
	pose.head = pose.neck + Vector2(glance * 1.5, -Tuning.HEAD_R - 2.0)
	pose.foot_a = Vector2(-13.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(13.0, Tuning.FOOT_Y)
	pose.arm_a_upper = PI * 0.5 - 0.35 + breath * 0.04
	pose.arm_b_upper = PI * 0.5 - 0.2 - breath * 0.04
	pose.eye = Vector2(2.0 + glance * 2.5, -1.0)


static func _run(pose: Dictionary, phase: float, ratio: float) -> void:
	var bob := sin(phase * 2.0) * 1.4 * ratio
	var lean := 2.0 + 3.5 * ratio
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + bob)
	pose.neck = pose.hip + Vector2(lean * 0.7, -Tuning.TORSO)
	pose.head = pose.neck + Vector2(lean * 0.45, -Tuning.HEAD_R - 2.0)
	var stride := 5.0 + 11.0 * ratio
	var lift := 3.0 + 6.0 * ratio
	pose.foot_a = Vector2(cos(phase) * stride, Tuning.FOOT_Y - maxf(0.0, -sin(phase)) * lift)
	pose.foot_b = Vector2(cos(phase + PI) * stride, Tuning.FOOT_Y - maxf(0.0, -sin(phase + PI)) * lift)
	var amp := 0.5 + 0.45 * ratio
	pose.arm_a_upper = PI * 0.5 + cos(phase) * amp
	pose.arm_a_lower = pose.arm_a_upper - (0.9 + 0.3 * ratio)
	pose.arm_b_upper = PI * 0.5 - cos(phase) * amp
	pose.arm_b_lower = pose.arm_b_upper - (0.9 + 0.3 * ratio)
	pose.eye = Vector2(2.0, -1.0)


static func _skid(pose: Dictionary) -> void:
	pose.hip = Vector2(-2.0, -Tuning.HIP_HEIGHT + 2.0)
	pose.neck = pose.hip + Vector2(-7.0, -Tuning.TORSO + 2.0)
	pose.head = pose.neck + Vector2(-4.0, -Tuning.HEAD_R - 2.0)
	pose.foot_a = Vector2(14.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(8.0, Tuning.FOOT_Y)
	pose.arm_a_upper = PI * 0.5 + 0.9
	pose.arm_a_lower = pose.arm_a_upper - 0.5
	pose.arm_b_upper = PI * 0.5 - 1.0
	pose.arm_b_lower = pose.arm_b_upper - 0.6
	pose.eye = Vector2(3.0, -1.0)


static func _air(pose: Dictionary, rising: bool) -> void:
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT - 1.0)
	pose.neck = pose.hip + Vector2(2.0, -Tuning.TORSO + 1.0)
	pose.head = pose.neck + Vector2(1.0, -Tuning.HEAD_R - 2.0)
	if rising:
		pose.foot_a = Vector2(8.0, Tuning.FOOT_Y - 12.0)
		pose.foot_b = Vector2(-4.0, Tuning.FOOT_Y - 5.0)
		pose.arm_a_upper = PI * 0.5 + 0.8
		pose.arm_a_lower = pose.arm_a_upper - 1.2
		pose.arm_b_upper = -0.4
		pose.arm_b_lower = -1.1
	else:
		pose.foot_a = Vector2(6.0, Tuning.FOOT_Y - 2.0)
		pose.foot_b = Vector2(-9.0, Tuning.FOOT_Y - 8.0)
		pose.arm_a_upper = PI * 0.5 + 1.2
		pose.arm_a_lower = pose.arm_a_upper - 0.3
		pose.arm_b_upper = PI * 0.5 - 1.2
		pose.arm_b_lower = pose.arm_b_upper - 0.3
	pose.eye = Vector2(2.0, -1.0)


static func _land(pose: Dictionary, impact: float) -> void:
	var squash := impact * Tuning.LAND_SQUASH
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + squash)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + squash * 0.4)
	pose.head = pose.neck + Vector2(0.0, -Tuning.HEAD_R - 2.0)
	var width := 10.0 + impact * 4.0
	pose.foot_a = Vector2(-width, Tuning.FOOT_Y)
	pose.foot_b = Vector2(width, Tuning.FOOT_Y)
	pose.arm_a_upper = PI * 0.5 + 1.0
	pose.arm_a_lower = pose.arm_a_upper - 0.6
	pose.arm_b_upper = PI * 0.5 - 1.0
	pose.arm_b_lower = pose.arm_b_upper - 0.6
	pose.eye = Vector2(2.0, -1.0)


static func _crouch(pose: Dictionary, charge: float) -> void:
	var crouch := 10.0 + charge * 4.0
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + crouch)
	pose.neck = pose.hip + Vector2(3.0 + charge * 3.0, -Tuning.TORSO + crouch * 0.3)
	pose.head = pose.neck + Vector2(2.0, -Tuning.HEAD_R - 2.0)
	var width := 11.0 + charge * 2.0
	pose.foot_a = Vector2(-width, Tuning.FOOT_Y)
	pose.foot_b = Vector2(width, Tuning.FOOT_Y)
	pose.arm_a_upper = PI * 0.5 + 1.1 + charge * 0.2
	pose.arm_a_lower = pose.arm_a_upper - 0.4
	pose.arm_b_upper = PI * 0.5 + 0.9 + charge * 0.2
	pose.arm_b_lower = pose.arm_b_upper - 0.5
	pose.eye = Vector2(3.0, -1.0)
