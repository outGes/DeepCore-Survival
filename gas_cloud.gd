extends CharacterBody2D

@onready var gas_cloud_pic = preload("res://assets/gas cloud.png")
@onready var sprite = $Sprite2D
@onready var coll = $DamageArea/CollisionShape2D
@onready var anim = $AnimationPlayer
@onready var player_trigger = $PlayerTrigger
var player = null
var player_in_gas = false

func _ready():
	z_index = 1000
	coll.scale = Vector2(0.01, 0.01)
	sprite.visible = false

func _physics_process(delta):
	if player and player_in_gas and player.is_alive:
		player.take_damage(1)
	move_and_slide()

func _on_player_trigger_body_entered(body):
	if body.name == "Player":
		scale = Vector2(0.01, 0.01)
		sprite.self_modulate = Color(1, 1, 1, 0.5)
		sprite.visible = true
		anim.play("growing_up")
		await anim.animation_finished
		queue_free()

func _on_damage_area_body_entered(body):
	if body.name == "Player":
		player = body
		player_in_gas = true

func _on_damage_area_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_in_gas = false
