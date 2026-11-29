class_name FlipPose
extends RefCounted

static func apply(pose: Dictionary, angle: float, hero: bool) -> void:
	if hero:
		pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + 2.0)
		pose.neck = pose.hip + Vector2(2.0, -Tuning.TORSO + 1.0)
		pose.head = pose.neck + Vector2(1.0, -Tuning.HEAD_R - 2.0)
		pose.foot_a = Vector2(-13.0, Tuning.FOOT_Y)
		pose.foot_b = Vector2(13.0, Tuning.FOOT_Y)
		pose.arm_a_upper = -0.35
		pose.arm_a_lower = -1.1
		pose.arm_b_upper = 1.9
		pose.arm_b_lower = 1.4
		pose.eye = Vector2(3.0, -1.0)
		return
	pose.ik = false
	var center := Tuning.BODY_CENTER
	pose.hip = center + Vector2(0.0, 8.0).rotated(angle)
	pose.neck = center + Vector2(0.0, -14.0).rotated(angle)
	pose.head = center + Vector2(0.0, -23.0).rotated(angle)
	pose.foot_a = center + Vector2(-7.0, 10.0).rotated(angle)
	pose.foot_b = center + Vector2(7.0, 8.0).rotated(angle)
	pose.knee_a = center + Vector2(-12.0, 4.0).rotated(angle)
	pose.knee_b = center + Vector2(12.0, 2.0).rotated(angle)
	pose.arm_a_upper = 1.9 + angle
	pose.arm_a_lower = -0.7 + angle
	pose.arm_b_upper = 1.6 + angle
	pose.arm_b_lower = -1.1 + angle
	pose.eye = Vector2(2.0, -1.0).rotated(angle)
