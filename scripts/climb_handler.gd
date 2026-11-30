class_name ClimbHandler
extends RefCounted

const CLIMB_STATES := [&"hanging", &"pull_up", &"wall_slide", &"wall_run"]
const AIR_STATES := [&"jump", &"fall", &"front_flip", &"air_backflip"]

static func handle(player: Stickman) -> void:
	var key := player.machine.current_name
	if key in CLIMB_STATES:
		return
	if key == &"vault" or key == &"dive" or key in [&"dive_land", &"roll", &"spin_dive"]:
		return
	if player.is_on_floor():
		return
	_ledge_check(player, key)
	if player.machine.current_name == &"hanging":
		return
	_wall_checks(player, key)

static func _wall_checks(player: Stickman, key: StringName) -> void:
	var wall_dir := _wall_dir(player)
	player.wall_dir = wall_dir
	if wall_dir == 0:
		return
	var sprinting := key == &"sprint" or key == &"fall" or key == &"jump"
	if sprinting and absf(player.velocity.x) > Tuning.WALL.run_min_speed and not _touching_wall_top(player, wall_dir):
		player.machine.change(&"wall_run")
	elif key in AIR_STATES or key == &"wall_slide":
		player.machine.change(&"wall_slide")

static func _wall_dir(player: Stickman) -> int:
	if ClimbProbe.check_wall(player, 1):
		return 1
	if ClimbProbe.check_wall(player, -1):
		return -1
	if player.is_on_wall():
		return int(signf(-player.get_wall_normal().x)) if player.get_wall_normal().x != 0.0 else 0
	return 0

static func _touching_wall_top(player: Stickman, wall_dir: int) -> bool:
	return ClimbProbe.check_ledge(player, player.facing, wall_dir)["ok"]

static func _ledge_check(player: Stickman, key: StringName) -> void:
	var info := ClimbProbe.check_ledge(player, player.facing, player.wall_dir)
	if not info["ok"]:
		return
	if key != &"jump" and key != &"fall" and key != &"wall_slide" and key != &"wall_run":
		return
	player.ledge_point_global = info["ledge"]
	player.wall_dir = info["wall_dir"]
	player.velocity = Vector2.ZERO
	var out := float(player.wall_dir) * (Tuning.SCALE.capsule_radius + Tuning.LEDGE.hang_out)
	player.global_position = player.ledge_point_global + Vector2(-out, Tuning.LEDGE.hang_drop)
	player.ledge_point_local = player.to_local(player.ledge_point_global)
	player.machine.change(&"hanging")
	player.register_trick(&"ledge_grab")
