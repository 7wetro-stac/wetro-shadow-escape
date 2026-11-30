class_name FlipPose
extends RefCounted

static func apply(pose: Dictionary, angle: float, hero: bool, tuck: float = 1.0) -> void:
	if hero:
		hero_pose(pose)
		return
	var center := Tuning.BODY_CENTER
	pose.ik = false
	pose.hip = center + Vector2(0.0, 9.0 * tuck).rotated(angle)
	pose.neck = center + Vector2(0.0, -13.0 * tuck).rotated(angle)
	pose.head = center + Vector2(0.0, -22.0 * tuck).rotated(angle)
	pose.knee_a = center + Vector2(-10.0 * tuck, 5.0 * tuck).rotated(angle)
	pose.knee_b = center + Vector2(10.0 * tuck, 3.0 * tuck).rotated(angle)
	pose.foot_a = center + Vector2(-8.0 * tuck, 10.0 * tuck).rotated(angle)
	pose.foot_b = center + Vector2(8.0 * tuck, 8.0 * tuck).rotated(angle)
	pose.shoulder_a = center + Vector2(-8.0, -8.0).rotated(angle)
	pose.shoulder_b = center + Vector2(8.0, -8.0).rotated(angle)
	pose.elbow_a = center + Vector2(-11.0 * tuck, -2.0 * tuck).rotated(angle)
	pose.elbow_b = center + Vector2(11.0 * tuck, -2.0 * tuck).rotated(angle)
	pose.hand_a = center + Vector2(-9.0 * tuck, 4.0 * tuck).rotated(angle)
	pose.hand_b = center + Vector2(9.0 * tuck, 4.0 * tuck).rotated(angle)
	pose.eye = Vector2(2.0, -1.0).rotated(angle)

static func hero_pose(pose: Dictionary) -> void:
	pose.ik = false
	pose.hip = Vector2(0.0, -Tuning.HIP_HEIGHT + 2.0)
	pose.neck = pose.hip + Vector2(2.0, -Tuning.TORSO + 1.0)
	pose.head = pose.neck + Vector2(1.0, -Tuning.HEAD_R - 2.0)
	pose.knee_a = Vector2(-10.0, -Tuning.HIP_HEIGHT + 4.0)
	pose.knee_b = Vector2(10.0, -Tuning.HIP_HEIGHT + 2.0)
	pose.foot_a = Vector2(-13.0, Tuning.FOOT_Y)
	pose.foot_b = Vector2(13.0, Tuning.FOOT_Y)
	pose.shoulder_a = pose.neck + Vector2(-7.0, 1.0)
	pose.shoulder_b = pose.neck + Vector2(7.0, 1.0)
	pose.elbow_a = pose.shoulder_a + Vector2(-2.0, -7.0)
	pose.elbow_b = pose.shoulder_b + Vector2(2.0, -7.0)
	pose.hand_a = pose.elbow_a + Vector2(1.0, -6.0)
	pose.hand_b = pose.elbow_b + Vector2(-1.0, -6.0)
	pose.eye = Vector2(3.0, -1.0)

static func dive_pose(pose: Dictionary, spinning: bool, angle: float) -> void:
	pose.ik = false
	var center := Tuning.BODY_CENTER + Vector2(0.0, 6.0)
	pose.hip = center + Vector2(10.0, 0.0).rotated(angle)
	pose.neck = center + Vector2(-8.0, -2.0).rotated(angle)
	pose.head = center + Vector2(-15.0, -3.0).rotated(angle)
	pose.knee_a = center + Vector2(14.0, -4.0 * Tuning.ACROBAT.flip_tuck).rotated(angle)
	pose.knee_b = center + Vector2(14.0, 4.0 * Tuning.ACROBAT.flip_tuck).rotated(angle)
	pose.foot_a = center + Vector2(19.0, -5.0 * Tuning.ACROBAT.flip_tuck).rotated(angle)
	pose.foot_b = center + Vector2(19.0, 5.0 * Tuning.ACROBAT.flip_tuck).rotated(angle)
	pose.shoulder_a = center + Vector2(-9.0, -3.0).rotated(angle)
	pose.shoulder_b = center + Vector2(-9.0, 3.0).rotated(angle)
	pose.elbow_a = center + Vector2(-16.0, -4.0).rotated(angle)
	pose.elbow_b = center + Vector2(-16.0, 4.0).rotated(angle)
	pose.hand_a = center + Vector2(-23.0, -4.0).rotated(angle)
	pose.hand_b = center + Vector2(-23.0, 4.0).rotated(angle)
	pose.eye = Vector2(-1.0, -1.0).rotated(angle)
