extends CharacterBody2D

@export var gravity_force: float = 1800.0
var gravity_direction: int = 1
var was_on_surface: bool = false

@onready var rect: ColorRect = $ColorRect
@onready var particles: CPUParticles2D = $CPUParticles2D

func _ready() -> void:
	# ゼリー爆発パーティクルの設定をコードでセットアップ
	particles.emitting = false
	particles.one_shot = true          # 1回だけ爆発する
	particles.explosiveness = 1.0      # 全粒を一斉に弾けさせる
	particles.amount = 35              # 飛び散るゼリーの粒の数
	particles.lifetime = 0.7           # 粒が消えるまでの時間（秒）
	particles.spread = 180.0           # 360度全方向に飛び散る
	particles.initial_velocity_min = 250.0
	particles.initial_velocity_max = 650.0
	particles.gravity = Vector2(0, 980) # 飛び散った粒が重力で下に落ちる
	particles.scale_amount_min = 6.0   # 粒の大きさ（最小）
	particles.scale_amount_max = 16.0  # 粒の大きさ（最大）
	particles.color = rect.color       # プレイヤー本体と同じ水色にする
	particles.position = Vector2(25, 25) # プレイヤーのど真ん中から発生

func _physics_process(delta: float) -> void:
	velocity.x = 0
	velocity.y += gravity_force * gravity_direction * delta
	move_and_slide()
	
	var is_on_surface: bool = is_on_floor() or is_on_ceiling()
	if is_on_surface and not was_on_surface:
		play_land_anim()
	was_on_surface = is_on_surface

func _unhandled_input(event: InputEvent) -> void:
	var is_space_pressed = event.is_action_pressed("ui_accept")
	var is_clicked = (event is InputEventMouseButton) and event.pressed and (event.button_index == MOUSE_BUTTON_LEFT)
	
	if is_space_pressed or is_clicked:
		if is_on_floor() or is_on_ceiling():
			flip_gravity()

func flip_gravity() -> void:
	gravity_direction *= -1
	play_stretch_anim()

func play_stretch_anim() -> void:
	var tween = create_tween()
	tween.tween_property(rect, "scale", Vector2(0.65, 1.4), 0.08)

func play_land_anim() -> void:
	var tween = create_tween()
	tween.tween_property(rect, "scale", Vector2(1.35, 0.65), 0.06)
	tween.tween_property(rect, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ゲームオーバー時にメインシーンから呼ばれる「ゼリー爆発」処理
func explode() -> void:
	# 本体の四角形と当たり判定を消す
	rect.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	# パーティクルを一斉発射！
	particles.restart()
	particles.emitting = true
