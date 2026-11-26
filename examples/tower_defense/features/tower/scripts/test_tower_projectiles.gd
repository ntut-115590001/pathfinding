extends Node2D
## 砲彈擋牆、彈跳與掛件測試場景：按 F6 可直接看四個區域的即時效果。

const FONT_PATH: String = "res://core/fonts/Cubic_11.woff2"

@onready var _blocked_enemy: Walker = $Q1Normal/BlockedEnemy
@onready var _bait_enemy: Walker = $Q2Bounce/BaitEnemy
@onready var _bounce_target: Walker = $Q2Bounce/BounceTarget
@onready var _double_bait: Walker = $Q3Limit/DoubleBait
@onready var _protected_enemy: Walker = $Q3Limit/ProtectedEnemy
@onready var _slow_enemy: Walker = $Q4Traits/SlowEnemy
@onready var _slow_outside: Walker = $Q4Traits/SlowOutside
@onready var _splash_main: Walker = $Q4Traits/SplashMain
@onready var _splash_neighbor: Walker = $Q4Traits/SplashNeighbor
@onready var _rock_block_enemy: Walker = $Q5RockBlock/BlockedByRock
@onready var _rock_bounce_bait: Walker = $Q6RockBounce/BounceBait
@onready var _rock_bounce_target: Walker = $Q6RockBounce/TargetBehindRock
@onready var _tower_health: Tower = $Q7TowerHealth/Tower
@onready var _spike_tower: Tower = $Q7TowerHealth/SpikeTower
@onready var _spike_contact_enemy: Walker = $Q7TowerHealth/SpikeContactEnemy
@onready var _spike_ranged_enemy: Walker = $Q7TowerHealth/SpikeRangedEnemy

@onready var _status_q1: Label = $UI/Q1Status
@onready var _status_q2: Label = $UI/Q2Status
@onready var _status_q3: Label = $UI/Q3Status
@onready var _status_q4: Label = $UI/Q4Status
@onready var _status_q5: Label = $UI/Q5Status
@onready var _status_q6: Label = $UI/Q6Status

var _elapsed: float = 0.0
var _pass_q1: bool = false
var _pass_q2: bool = false
var _pass_q3: bool = false
var _pass_q4: bool = false
var _pass_q5: bool = false
var _pass_q6: bool = false
var _pass_q7: bool = false
var _reported_headless: bool = false


func _ready() -> void:
	var font: Font = load(FONT_PATH) as Font
	for label: Node in $UI.get_children():
		if label is Label and font != null:
			(label as Label).add_theme_font_override("font", font)

	var map_loader: MapLoader = $RockMapLoader as MapLoader
	map_loader.map = TDMap.new()
	map_loader.map.size = Vector2i(40, 22)
	map_loader.map.ensure()
	_mark_rock(map_loader.map, Vector2i(34, 12))
	_mark_rock(map_loader.map, Vector2i(34, 20))
	_tower_health.damage(2.0)

	for wall_path: NodePath in [
		NodePath("Q1Normal/BlockWall"),
		NodePath("Q2Bounce/BounceWall"),
		NodePath("Q3Limit/FirstWall"),
		NodePath("Q3Limit/SecondWall"),
	]:
		var wall: Node = get_node(wall_path)
		wall.add_to_group("buildings")


func _process(delta: float) -> void:
	_elapsed += delta
	_update_checks()
	_keep_demo_alive()
	if DisplayServer.get_name() == "headless" and not _reported_headless and _elapsed >= 2.0:
		_reported_headless = true
		var results: Array[bool] = [_pass_q1, _pass_q2, _pass_q3, _pass_q4, _pass_q5, _pass_q6, _pass_q7]
		print("Q1 一般砲彈撞牆消失：", "PASS" if _pass_q1 else "FAIL")
		print("Q2 彈跳砲彈反彈打中怪：", "PASS" if _pass_q2 else "FAIL")
		print("Q3 彈跳砲彈最多反彈一次：", "PASS" if _pass_q3 else "FAIL")
		print("Q4 範圍緩速不造成傷害：", "PASS" if _pass_q4 else "FAIL")
		print("Q5 岩石擋下砲彈：", "PASS" if _pass_q5 else "FAIL")
		print("Q6 砲彈撞岩石反彈：", "PASS" if _pass_q6 else "FAIL")
		print("Q7 地刺塔接觸傷害、不射砲彈且可通過：", "PASS" if _pass_q7 else "FAIL")
		if not results.has(false):
			print("全部 PASS")
		get_tree().quit(0 if not results.has(false) else 1)


func _update_checks() -> void:
	if _elapsed >= 1.2 and is_instance_valid(_blocked_enemy) and is_equal_approx(_blocked_enemy.health, _blocked_enemy.max_health):
		_pass_q1 = true
	if is_instance_valid(_bounce_target) and _bounce_target.health < _bounce_target.max_health and is_instance_valid(_bait_enemy) and is_equal_approx(_bait_enemy.health, _bait_enemy.max_health):
		_pass_q2 = true
	if _elapsed >= 1.4 and is_instance_valid(_protected_enemy) and is_equal_approx(_protected_enemy.health, _protected_enemy.max_health) and is_instance_valid(_double_bait) and is_equal_approx(_double_bait.health, _double_bait.max_health):
		_pass_q3 = true
	if is_instance_valid(_slow_enemy) and _slow_enemy.is_slowed() \
			and is_instance_valid(_slow_outside) and not _slow_outside.is_slowed() \
			and is_equal_approx(_slow_enemy.health, _slow_enemy.max_health) \
			and is_instance_valid(_splash_main) and _splash_main.health < _splash_main.max_health \
			and is_instance_valid(_splash_neighbor) and _splash_neighbor.health < _splash_neighbor.max_health:
		_pass_q4 = true
	if _elapsed >= 1.2 and is_instance_valid(_rock_block_enemy) \
			and is_equal_approx(_rock_block_enemy.health, _rock_block_enemy.max_health):
		_pass_q5 = true
	if is_instance_valid(_rock_bounce_bait) and _rock_bounce_bait.health < _rock_bounce_bait.max_health \
			and is_instance_valid(_rock_bounce_target) \
			and is_equal_approx(_rock_bounce_target.health, _rock_bounce_target.max_health):
		_pass_q6 = true
	if is_instance_valid(_tower_health) and is_equal_approx(_tower_health.health, _tower_health.max_health - 2.0) \
			and is_instance_valid(_spike_contact_enemy) and _spike_contact_enemy.health < _spike_contact_enemy.max_health \
			and is_instance_valid(_spike_ranged_enemy) and is_equal_approx(_spike_ranged_enemy.health, _spike_ranged_enemy.max_health) \
			and _spike_tower.enemy_passable and _spike_tower.contact_damage_radius > 0.0 \
			and _spike_tower.attack_damage > 0.0 and _spike_tower.slow_radius == 0.0:
		_pass_q7 = true

	_status_q1.text = "狀態：通過（牆後怪 %d/%d）" % [ceili(_blocked_enemy.health), ceili(_blocked_enemy.max_health)] if _pass_q1 else "狀態：測試中..."
	_status_q2.text = "狀態：通過（反彈命中，靶怪 %d/%d）" % [ceili(_bounce_target.health), ceili(_bounce_target.max_health)] if _pass_q2 else "狀態：等待反彈命中..."
	_status_q3.text = "狀態：通過（撞第二面牆消失）" if _pass_q3 else "狀態：測試中..."
	_status_q4.text = "狀態：通過（範圍緩速，無傷害）" if _pass_q4 else "狀態：等待範圍效果..."
	_status_q5.text = "狀態：通過（岩石擋彈）" if _pass_q5 else "狀態：測試中..."
	_status_q6.text = "狀態：通過（撞岩石反彈）" if _pass_q6 else "狀態：測試中..."


func _mark_rock(map: TDMap, cell: Vector2i) -> void:
	var points: Vector2i = map.points()
	var center_point: Vector2i = cell * TDMap.SUB + Vector2i(TDMap.SUB / 2, TDMap.SUB / 2)
	map.rock[center_point.y * points.x + center_point.x] = 255


func _keep_demo_alive() -> void:
	for walker: Walker in [_bounce_target, _slow_enemy, _splash_main, _splash_neighbor, _rock_bounce_bait]:
		if is_instance_valid(walker) and walker.health <= 4.0:
			walker.health = walker.max_health
			walker.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.11, 0.13, 0.16))
	draw_line(Vector2(640, 0), Vector2(640, 720), Color(0.28, 0.32, 0.38), 2.0)
	draw_line(Vector2(0, 360), Vector2(1280, 360), Color(0.28, 0.32, 0.38), 2.0)
