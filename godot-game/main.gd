extends Node2D

@export var obstacle_scene: PackedScene = preload("res://obstacle.tscn")

# 基準のスピードと上限スピード
@export var base_speed: float = 450.0
@export var max_speed: float = 1100.0

var score: float = 0.0
var is_game_over: bool = false

func _ready() -> void:
	$Timer.timeout.connect(_on_timer_timeout)
	$GameOverUI/RetryButton.pressed.connect(_on_retry_button_pressed)

func _process(delta: float) -> void:
	if is_game_over:
		return
	
	score += delta * 10.0
	$ScoreLabel.text = "Score: " + str(int(score))

func _on_timer_timeout() -> void:
	if is_game_over:
		return
		
	var obstacle = obstacle_scene.instantiate()
	var spawn_x: float = 1200.0
	var spawn_y: float = 40.0 if randf() < 0.5 else 548.0
	obstacle.position = Vector2(spawn_x, spawn_y)
	
	# スコアに応じてスピードを計算（スコア1点につき +3.0 加速、最大1100まで）
	var current_speed: float = min(base_speed + score * 3.0, max_speed)
	obstacle.speed = current_speed
	
	add_child(obstacle)
	
	# スピードが上がった分だけ、次の障害物が出るまでの時間も短くする（最短0.65秒まで）
	var new_wait_time: float = max(1.5 - (score * 0.004), 0.65)
	$Timer.wait_time = new_wait_time

func game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	
	# 1. 新しい障害物の出現を止める
	$Timer.stop()
	
	# 2. 今画面にあるすべての障害物（ステージ）の動きをピタッと止める
	for child in get_children():
		if child is Area2D:
			child.set_physics_process(false)
	
	# 3. プレイヤーの操作を止め、ゼリー爆発を発生させる！
	$Player.set_physics_process(false)
	$Player.set_process_unhandled_input(false)
	$Player.explode()
	
	# 4. ゲームオーバー画面を表示する
	$GameOverUI.visible = true

func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()

func _unhandled_input(event: InputEvent) -> void:
	if not is_game_over:
		return
		
	var is_space = event.is_action_pressed("ui_accept")
	var is_click = (event is InputEventMouseButton) and event.pressed and (event.button_index == MOUSE_BUTTON_LEFT)
	
	if is_space or is_click:
		get_tree().reload_current_scene()
