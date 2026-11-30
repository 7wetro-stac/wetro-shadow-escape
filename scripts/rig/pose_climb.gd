class_name PoseClimb
extends RefCounted

static func hang(pose: Dictionary, player: Node2D) -> void:
	pose.ik = false
	var ledge: Vector2 = player.get("ledge_point_local")
	var wall_dir := int(player.get("wall_dir"))
	var body_x := -float(wall_dir) * Tuning.LEDGE.hang_out
	pose.hip = Vector2(body_x, -Tuning.LEDGE.hang_drop + 4.0)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + 3.0)
	pose.head = pose.neck + Vector2(float(-wall_dir) * 1.0, -Tuning.HEAD_R - 2.0)
	pose.foot_a = pose.hip + Vector2(-3.0 * -wall_dir, 14.0)
	pose.foot_b = pose.hip + Vector2(3.0 * -wall_dir, 16.0)
	pose.knee_a = pose.hip + Vector2(-2.0 * -wall_dir, 8.0)
	pose.knee_b = pose.hip + Vector2(2.0 * -wall_dir, 9.0)
	_put_hands(pose, ledge + Vector2(-2.0, 0.0), ledge + Vector2(2.0, 0.0))
	pose.eye = Vector2(float(wall_dir) * 1.5, -1.0)

static func pull_up(pose: Dictionary, player: Node2D) -> void:
	pose.ik = false
	var ledge: Vector2 = player.get("ledge_point_local")
	var wall_dir := int(player.get("wall_dir"))
	var body_x := -float(wall_dir) * Tuning.LEDGE.hang_out
	pose.hip = Vector2(body_x, -Tuning.LEDGE.hang_drop + 10.0)
	pose.neck = pose.hip + Vector2(0.0, -Tuning.TORSO + 2.0)
	pose.head = pose.neck + Vector2(0.0, -Tuning.HEAD_R - 2.0)
	pose.foot_a = pose.hip + Vector2(-4.0, 12.0)
	pose.foot_b = pose.hip + Vector2(4.0, 14.0)
	pose.knee_a = pose.hip + Vector2(-3.0, 7.0)
	pose.knee_b = pose.hip + Vector2(3.0, 8.0)
	_put_hands(pose, ledge + Vector2(-2.0, 0.0), ledge + Vector2(2.0, 0.0))
	pose.eye = Vector2(1.0, -1.0)

static func wall(pose: Dictionary, state: StringName) -> void:
	pose.hip = Vector2(-2.0, -Tuning.HIP_HEIGHT + 1.0)
	pose.neck = pose.hip + Vector2(-3.0, -Tuning.TORSO + 1.0)
	pose.head = pose.neck + Vector2(-2.0, -Tuning.HEAD_R - 2.0)
	if state == &"wall_run":
		pose.foot_a = Vector2(3.0, Tuning.FOOT_Y - 8.0)
		pose.foot_b = Vector2(-2.0, Tuning.FOOT_Y + 2.0)
	else:
		pose.foot_a = Vector2(2.0, Tuning.FOOT_Y - 2.0)
		pose.foot_b = Vector2(-4.0, Tuning.FOOT_Y + 4.0)
	pose.knee_a = Vector2(4.0, -Tuning.HIP_HEIGHT + 8.0)
	pose.knee_b = Vector2(0.0, -Tuning.HIP_HEIGHT + 12.0)
	_set_arm(pose, true, PI * 0.5 - 1.4, PI * 0.5 - 1.9)
	_set_arm(pose, false, PI * 0.5 - 1.1, PI * 0.5 - 1.7)
	pose.eye = Vector2(1.0, -1.0)

static func vault(pose: Dictionary) -> void:
	pose.hip = Vector2(2.0, -Tuning.HIP_HEIGHT + 3.0)
	pose.neck = pose.hip + Vector2(4.0, -Tuning.TORSO + 2.0)
	pose.head = pose.neck + Vector2(3.0, -Tuning.HEAD_R - 1.0)
	pose.foot_a = Vector2(10.0, Tuning.FOOT_Y - 6.0)
	pose.foot_b = Vector2(-6.0, Tuning.FOOT_Y + 1.0)
	pose.knee_a = Vector2(8.0, -Tuning.HIP_HEIGHT + 10.0)
	pose.knee_b = Vector2(-4.0, -Tuning.HIP_HEIGHT + 4.0)
	_set_arm(pose, true, PI * 0.5 + 0.6, PI * 0.5 + 0.1)
	_set_arm(pose, false, PI * 0.5 - 0.9, PI * 0.5 - 1.5)
	pose.eye = Vector2(2.0, -1.0)

static func _put_hands(pose: Dictionary, ha: Vector2, hb: Vector2) -> void:
	var sa := pose.neck + Vector2(-7.0, 1.0)
	var sb := pose.neck + Vector2(7.0, 1.0)
	pose.shoulder_a = sa
	pose.shoulder_b = sb
	pose.elbow_a = PoseUtil.arm_ik(sa, ha, 1.0)
	pose.elbow_b = PoseUtil.arm_ik(sb, hb, -1.0)
	pose.hand_a = ha
	pose.hand_b = hb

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
