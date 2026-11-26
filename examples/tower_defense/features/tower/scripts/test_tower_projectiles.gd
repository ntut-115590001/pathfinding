extends Node2D
## 砲彈擋牆、彈跳與掛件測試場景：按 F6 可直接看四個區域的即時效果。

const FONT_PATH: String = "res://core/fonts/Cubic_11.woff2"

@onready var _blocked_enemy: Walker = $Q1Normal/BlockedEnemy
@onready var _bait_enemy: Walker = $Q2Bounce/BaitEnemy
@onready var _bounce_target: Walker = $Q2Bounce/BounceTarget
@onready var _double_bait: Walker = $Q3Limit/DoubleBait
@onready var _protected_enemy: Walker = $Q3Limit/ProtectedEnemy
@onready var _slow_enemy: Walker = $Q4Traits/SlowEnemy
@onready var _splash_main: Walker = $Q4Traits/SplashMain
@onready var _splash_neighbor: Walker = $Q4Traits/SplashNeighbor

@onready var _status_q1: Label = $UI/Q1Status
@onready var _status_q2: Label = $UI/Q2Status
@onready var _status_q3: Label = $UI/Q3Status
@onready var _status_q4: Label = $UI/Q4Status

var _elapsed: float = 0.0
var _pass_q1: bool = false
var _pass_q2: bool = false
var _pass_q3: bool = false
var _pass_q4: bool = false
var _reported_headless: bool = false


func _ready() -> void:
	var font: Font = load(FONT_PATH) as Font
	for label: Node in $UI.get_children():
		if label is Label and font != null:
			(label as Label).add_theme_font_override("font", font)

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
		print("Q1 一般砲彈撞牆消失：", "PASS" if _pass_q1 else "FAIL")
		print("Q2 彈跳砲彈反彈打中怪：", "PASS" if _pass_q2 else "FAIL")
		print("Q3 彈跳砲彈最多反彈一次：", "PASS" if _pass_q3 else "FAIL")
		print("Q4 緩速與範圍掛件生效：", "PASS" if _pass_q4 else "FAIL")


func _update_checks() -> void:
	if _elapsed >= 1.2 and is_instance_valid(_blocked_enemy) and is_equal_approx(_blocked_enemy.health, _blocked_enemy.max_health):
		_pass_q1 = true
	if is_instance_valid(_bounce_target) and _bounce_target.health < _bounce_target.max_health and is_instance_valid(_bait_enemy) and is_equal_approx(_bait_enemy.health, _bait_enemy.max_health):
		_pass_q2 = true
	if _elapsed >= 1.4 and is_instance_valid(_protected_enemy) and is_equal_approx(_protected_enemy.health, _protected_enemy.max_health) and is_instance_valid(_double_bait) and is_equal_approx(_double_bait.health, _double_bait.max_health):
		_pass_q3 = true
	if is_instance_valid(_slow_enemy) and _slow_enemy.is_slowed() \
			and is_instance_valid(_splash_main) and _splash_main.health < _splash_main.max_health \
			and is_instance_valid(_splash_neighbor) and _splash_neighbor.health < _splash_neighbor.max_health:
		_pass_q4 = true

	_status_q1.text = "狀態：通過（牆後怪 %d/%d）" % [ceili(_blocked_enemy.health), ceili(_blocked_enemy.max_health)] if _pass_q1 else "狀態：測試中..."
	_status_q2.text = "狀態：通過（反彈命中，靶怪 %d/%d）" % [ceili(_bounce_target.health), ceili(_bounce_target.max_health)] if _pass_q2 else "狀態：等待反彈命中..."
	_status_q3.text = "狀態：通過（撞第二面牆消失）" if _pass_q3 else "狀態：測試中..."
	_status_q4.text = "狀態：通過（緩速＋濺射正常）" if _pass_q4 else "狀態：等待掛件命中..."


func _keep_demo_alive() -> void:
	for walker: Walker in [_bounce_target, _slow_enemy, _splash_main, _splash_neighbor]:
		if is_instance_valid(walker) and walker.health <= 4.0:
			walker.health = walker.max_health
			walker.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.11, 0.13, 0.16))
	draw_line(Vector2(640, 0), Vector2(640, 720), Color(0.28, 0.32, 0.38), 2.0)
	draw_line(Vector2(0, 360), Vector2(1280, 360), Color(0.28, 0.32, 0.38), 2.0)
