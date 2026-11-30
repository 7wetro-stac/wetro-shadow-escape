class_name StickmanPose
extends RefCounted

static func build(player: Node2D, state: StringName, time: float, phase: float, glance: float, impact: float) -> Dictionary:
	var pose := PoseStyles.base()
	var velocity: Vector2 = player.get("velocity")
	var ratio := clampf(absf(velocity.x) / Tuning.SPRINT_SPEED, 0.0, 1.0)
	match state:
		&"idle":
			PoseStyles.idle(pose, time, glance)
		&"run", &"sprint":
			PoseStyles.run(pose, phase, ratio)
		&"skid":
			PoseStyles.skid(pose)
		&"jump":
			PoseStyles.air(pose, true)
		&"fall":
			PoseStyles.air(pose, false)
		&"land", &"stand_up":
			PoseStyles.land(pose, impact)
		&"stun":
			PoseStyles.stun(pose)
		&"crouch_charge":
			PoseStyles.crouch(pose, player.get("charge"))
		&"backflip_turn":
			FlipPose.apply(pose, player.get("flip_angle"), player.get("hero_pose"))
		&"front_flip", &"air_backflip":
			FlipPose.apply(pose, player.get("flip_angle"), false, Tuning.ACROBAT.flip_tuck)
		&"dive":
			FlipPose.dive_pose(pose, false, 0.0)
		&"spin_dive":
			FlipPose.dive_pose(pose, true, player.get("flip_angle"))
		&"dive_land", &"roll":
			PoseStyles.dive_land(pose)
		&"hanging":
			PoseClimb.hang(pose, player)
		&"pull_up":
			PoseClimb.pull_up(pose, player)
		&"wall_slide", &"wall_run":
			PoseClimb.wall(pose, state)
		&"vault":
			PoseClimb.vault(pose)
	if pose.get("ik", true):
		PoseUtil.solve_legs(pose)
	var facing := int(player.get("facing"))
	if facing < 0 and not _skip_mirror(state, player):
		PoseUtil.mirror(pose)
	PoseUtil.clamp_pose(pose)
	return pose

static func _skip_mirror(state: StringName, player: Node2D) -> bool:
	if state == &"hanging" or state == &"pull_up":
		return true
	if state == &"backflip_turn" and not player.get("hero_pose"):
		return true
	if state in [&"front_flip", &"air_backflip", &"spin_dive"]:
		return true
	return false
