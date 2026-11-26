class_name TowerProjectile
extends Node2D
## 砲塔發射的砲彈：沿飛行路線檢查建物、岩石與敵人（enemies）。
## 撞牆反應分為擋下消失（BLOCK）、反彈一次（BOUNCE_ONCE）、打壞牆（DAMAGE_WALL）。

## 撞到敵人時先扣血再發出此訊號，讓塔轉發 Tower.hit 給掛件
signal enemy_hit(enemy: Node2D, damage: float)

## 砲彈撞牆反應
enum WallResponse { BLOCK, BOUNCE_ONCE, DAMAGE_WALL }

## 飛行速度（像素／秒）
@export_range(50.0, 1200.0, 10.0, "suffix:px/s") var speed: float = 420.0
## 命中判定半徑（像素）
@export_range(1.0, 20.0, 0.5, "suffix:px") var hit_radius: float = 4.0
## 最長存活秒數（避免反彈後飛出畫面一直存在）
@export_range(0.5, 10.0, 0.5, "suffix:秒") var max_lifetime: float = 3.0

## 牆的碰撞半徑（對應 32x32 格子的一半，確保相鄰牆面之間不漏彈）
const WALL_HALF_SIZE: Vector2 = Vector2(16.0, 16.0)
## 最多反彈次數
const MAX_BOUNCES: int = 1

var _target: Node2D
var _source_tower: Node2D
var _damage: float = 1.0
var _wall_response: int = WallResponse.BLOCK
var _wall_damage: float = 0.0
var _direction: Vector2 = Vector2.RIGHT
var _bounces: int = 0
var _last_bounced_wall: Node2D
var _last_bounced_rock_cell: Vector2i = Vector2i(-1, -1)
var _lifetime: float = 0.0


## 設定目標、傷害與撞牆反應
func setup(target: Node2D, p_damage: float, p_wall_response: int = WallResponse.BLOCK, p_wall_damage: float = 0.0, source_tower: Node2D = null) -> void:
	_target = target
	_source_tower = source_tower
	_damage = p_damage
	_wall_response = p_wall_response
	_wall_damage = p_wall_damage
	if _target != null and is_instance_valid(_target):
		var diff: Vector2 = _target.global_position - global_position
		_direction = diff.normalized() if diff.length_squared() > 0.0001 else Vector2.RIGHT
	queue_redraw()


func _physics_process(delta: float) -> void:
	_lifetime += delta
	if _lifetime >= max_lifetime:
		queue_free()
		return

	# 尚未反彈前微調朝向目標（避免高速怪閃過）；反彈後保持反射方向直線飛行
	if _bounces == 0 and _target != null and is_instance_valid(_target) and not _is_dead(_target):
		var diff: Vector2 = _target.global_position - global_position
		if diff.length_squared() > 0.0001:
			_direction = diff.normalized()

	var remaining: float = speed * delta
	var steps: int = 0
	while remaining > 0.001 and steps < 4:
		steps += 1
		var from_pos: Vector2 = global_position
		var to_pos: Vector2 = from_pos + _direction * remaining
		var wall_hit: Dictionary = _find_earliest_wall_hit(from_pos, to_pos)
		var enemy_hit_info: Dictionary = _find_earliest_enemy_hit(from_pos, to_pos)

		var wall_t: float = float(wall_hit.get("t", 2.0))
		var enemy_t: float = float(enemy_hit_info.get("t", 2.0))

		if not enemy_hit_info.is_empty() and enemy_t <= wall_t:
			var enemy: Node2D = enemy_hit_info["enemy"] as Node2D
			global_position = enemy_hit_info["point"] as Vector2
			enemy.call("damage", _damage)
			enemy_hit.emit(enemy, _damage)
			queue_free()
			return

		if not wall_hit.is_empty():
			var wall: Node2D = wall_hit.get("wall") as Node2D
			var hit_point: Vector2 = wall_hit["point"] as Vector2
			var hit_normal: Vector2 = wall_hit["normal"] as Vector2
			match _wall_response:
				WallResponse.BOUNCE_ONCE:
					if _bounces >= MAX_BOUNCES:
						global_position = hit_point
						queue_free()
						return
					_bounces += 1
					_last_bounced_wall = wall
					if bool(wall_hit.get("is_rock", false)):
						_last_bounced_rock_cell = Vector2i(wall_hit["rock_cell"])
					_direction = _direction.bounce(hit_normal).normalized()
					global_position = hit_point + hit_normal * 0.5
					remaining *= (1.0 - wall_t)
					queue_redraw()
					continue
				WallResponse.DAMAGE_WALL:
					if wall != null and wall.has_method("damage_from_tower"):
						wall.call("damage_from_tower", _wall_damage)
					global_position = hit_point
					queue_free()
					return
				_:
					global_position = hit_point
					queue_free()
					return

		global_position = to_pos
		break


func _find_earliest_wall_hit(from_pos: Vector2, to_pos: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_t: float = 2.0
	for node: Node in get_tree().get_nodes_in_group("buildings"):
		var building: Node2D = node as Node2D
		if building == null or not is_instance_valid(building) or building == _source_tower or building == _last_bounced_wall:
			continue
		var broken: Variant = building.get("is_broken")
		if broken == null or bool(broken):
			continue
		var hit: Dictionary = _segment_aabb_hit(from_pos, to_pos, building.global_position, WALL_HALF_SIZE)
		if not hit.is_empty() and float(hit["t"]) < best_t:
			best_t = float(hit["t"])
			best = hit
			best["wall"] = building
	var rock_hit: Dictionary = _find_earliest_rock_hit(from_pos, to_pos)
	if not rock_hit.is_empty() and float(rock_hit["t"]) < best_t:
		best = rock_hit
	return best


func _find_earliest_rock_hit(from_pos: Vector2, to_pos: Vector2) -> Dictionary:
	var loader: Node2D = get_tree().get_first_node_in_group("map_loader") as Node2D
	if loader == null:
		return {}
	var map: Resource = loader.get("map") as Resource
	if map == null:
		return {}
	var from_local: Vector2 = loader.to_local(from_pos)
	var to_local: Vector2 = loader.to_local(to_pos)
	var first_cell: Vector2i = Vector2i(map.call("cell_at", Vector2(minf(from_local.x, to_local.x), minf(from_local.y, to_local.y))))
	var last_cell: Vector2i = Vector2i(map.call("cell_at", Vector2(maxf(from_local.x, to_local.x), maxf(from_local.y, to_local.y))))
	var map_size: Vector2i = Vector2i(map.get("size"))
	var cell_size: Vector2 = Vector2(map.call("cell_center", Vector2i(1, 1))) - Vector2(map.call("cell_center", Vector2i.ZERO))
	var best: Dictionary = {}
	var best_t: float = 2.0
	for y: int in range(maxi(first_cell.y, 0), mini(last_cell.y, map_size.y - 1) + 1):
		for x: int in range(maxi(first_cell.x, 0), mini(last_cell.x, map_size.x - 1) + 1):
			var cell: Vector2i = Vector2i(x, y)
			if cell == _last_bounced_rock_cell or not bool(map.call("is_rock", cell)):
				continue
			var center: Vector2 = loader.to_global(Vector2(map.call("cell_center", cell)))
			var hit: Dictionary = _segment_aabb_hit(from_pos, to_pos, center, cell_size / 2.0)
			if not hit.is_empty() and float(hit["t"]) < best_t:
				best_t = float(hit["t"])
				best = hit
				best["is_rock"] = true
				best["rock_cell"] = cell
	return best


func _find_earliest_enemy_hit(from_pos: Vector2, to_pos: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_t: float = 2.0
	var seg: Vector2 = to_pos - from_pos
	var seg_len_sq: float = seg.length_squared()
	if seg_len_sq < 0.000001:
		return best

	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Node2D = node as Node2D
		if enemy == null or not is_instance_valid(enemy) or not enemy.has_method("damage") or _is_dead(enemy):
			continue
		var enemy_radius_val: Variant = enemy.get("radius")
		var combined_radius: float = (float(enemy_radius_val) if enemy_radius_val != null else 10.0) + hit_radius
		var t: float = clampf((enemy.global_position - from_pos).dot(seg) / seg_len_sq, 0.0, 1.0)
		var closest: Vector2 = from_pos + seg * t
		if closest.distance_squared_to(enemy.global_position) <= combined_radius * combined_radius and t < best_t:
			best_t = t
			best = {
				"enemy": enemy,
				"t": t,
				"point": closest,
			}
	return best


func _segment_aabb_hit(from_pos: Vector2, to_pos: Vector2, center: Vector2, half: Vector2) -> Dictionary:
	var delta: Vector2 = to_pos - from_pos
	var min_b: Vector2 = center - half
	var max_b: Vector2 = center + half
	var t_min: float = 0.0
	var t_max: float = 1.0
	var hit_normal: Vector2 = Vector2.ZERO

	for axis: int in 2:
		var p: float = from_pos.x if axis == 0 else from_pos.y
		var d: float = delta.x if axis == 0 else delta.y
		var b_min: float = min_b.x if axis == 0 else min_b.y
		var b_max: float = max_b.x if axis == 0 else max_b.y
		if absf(d) < 0.000001:
			if p <= b_min or p >= b_max:
				return {}
		else:
			var inv_d: float = 1.0 / d
			var t1: float = (b_min - p) * inv_d
			var t2: float = (b_max - p) * inv_d
			var normal_sign: float = -1.0
			if t1 > t2:
				var tmp: float = t1
				t1 = t2
				t2 = tmp
				normal_sign = 1.0
			if t1 > t_min:
				t_min = t1
				hit_normal = Vector2(normal_sign, 0.0) if axis == 0 else Vector2(0.0, normal_sign)
			t_max = minf(t_max, t2)
			if t_min >= t_max:
				return {}

	if hit_normal == Vector2.ZERO:
		hit_normal = -delta.normalized()
	return {
		"t": t_min,
		"point": from_pos + delta * t_min,
		"normal": hit_normal,
	}


func _is_dead(enemy: Node2D) -> bool:
	var health: Variant = enemy.get("health")
	return health != null and float(health) <= 0.0


func _draw() -> void:
	var bullet_color: Color = Color(1.0, 0.92, 0.45)
	if _wall_response == WallResponse.BOUNCE_ONCE:
		bullet_color = Color(0.45, 1.0, 0.85) if _bounces == 0 else Color(0.95, 1.0, 0.45)
	elif _wall_response == WallResponse.DAMAGE_WALL:
		bullet_color = Color(1.0, 0.5, 0.3)
	var tail: Vector2 = -_direction * 10.0
	draw_line(tail, Vector2.ZERO, Color(bullet_color, 0.55), 3.0)
	draw_circle(Vector2.ZERO, hit_radius + 1.0, bullet_color.darkened(0.45))
	draw_circle(Vector2.ZERO, hit_radius, bullet_color)
