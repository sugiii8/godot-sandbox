extends Area2D

@export var speed: float = 450.0

func _ready() -> void:
	# 誰かがこの障害物にぶつかった時のシグナルを繋ぐ
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -100:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	# ぶつかった相手が「Player」という名前だったら、メインシーンのゲームオーバー処理を呼ぶ
	if body.name == "Player":
		get_parent().game_over()
