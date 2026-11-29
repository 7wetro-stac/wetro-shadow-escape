class_name ClimbProbe
extends RefCounted

static func _ray(player: CharacterBody2D, from: Vector2, to: Vector2) -> Dictionary:
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, 1, [player.get_rid()])
	return space.intersect_ray(query)

static func check_ledge(player: CharacterBody2D, facing: int, dir: int) -> Dictionary:
	var result := {"ok": false, "ledge": Vector2.ZERO, "wall_dir": 0}
	var probe_dir := dir if dir != 0 else facing
	if probe_dir == 0:
		return result
	var r := Tuning.SCALE.capsule_radius
	var hand_y := player.global_position.y - Tuning.LEDGE.hand_height
	var origin := Vector2(player.global_position.x, hand_y)
	var wall := _ray(player, origin, origin + Vector2(float(probe_dir) * (r + Tuning.LEDGE.reach), 0.0))
	if wall.is_empty():
		return result
	var wall_front_x := wall["position"].x
	var outside_x := wall_front_x + float(probe_dir) * 2.0
	var down_from := Vector2(outside_x, hand_y - Tuning.LEDGE.grab_range)
	var top := _ray(player, down_from, down_from + Vector2(0.0, Tuning.LEDGE.grab_range * 2.0 + 8.0))
	if top.is_empty():
		return result
	var ledge_y := top["position"].y
	if ledge_y < hand_y - Tuning.LEDGE.grab_range or ledge_y > hand_y + Tuning.LEDGE.grab_range:
		return result
	var normal: Vector2 = top["normal"]
	if normal.y > -0.5:
		return result
	result["ok"] = true
	result["wall_dir"] = probe_dir
	result["ledge"] = Vector2(wall_front_x + float(probe_dir) * Tuning.LEDGE.hang_out, ledge_y)
	return result

static func check_wall(player: CharacterBody2D, wall_dir: int) -> bool:
	if wall_dir == 0:
		return false
	var r := Tuning.SCALE.capsule_radius
	var origin := player.global_position + Vector2(0.0, -Tuning.LEDGE.hand_height)
	var hit := _ray(player, origin, origin + Vector2(float(wall_dir) * (r + 4.0), 0.0))
	return not hit.is_empty()

static func check_vault(player: CharacterBody2D, facing: int, speed: float) -> Dictionary:
	var result := {"ok": false, "speed": speed}
	if speed < Tuning.VAULT.min_speed or facing == 0:
		return result
	var r := Tuning.SCALE.capsule_radius
	var front := player.global_position + Vector2(float(facing) * (r + Tuning.VAULT.reach), -Tuning.VAULT.max_height * 0.5)
	var hit := _ray(player, player.global_position + Vector2(0.0, -Tuning.VAULT.max_height * 0.5), front)
	if hit.is_empty():
		return result
	var obstacle_x := hit["position"].x
	var floor_top := player.global_position.y + Tuning.SCALE.capsule_stand
	var top_from := Vector2(obstacle_x + float(facing) * 2.0, player.global_position.y - Tuning.VAULT.max_height * 2.0)
	var top := _ray(player, top_from, top_from + Vector2(0.0, Tuning.VAULT.max_height * 3.0 + Tuning.SCALE.capsule_stand))
	if top.is_empty():
		return result
	var obstacle_h := floor_top - top["position"].y
	if obstacle_h > Tuning.VAULT.max_height or obstacle_h < 2.0:
		return result
	result["ok"] = true
	return result
