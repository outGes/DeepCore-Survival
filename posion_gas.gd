extends Area2D

@onready var lava_sprite = $ColorRect
@onready var anim = $AnimationPlayer

var rise_speed = 0.1
var is_rising = false
var player = null
var player_is_in = false

func _ready():
	z_index = 1000
	await get_tree().create_timer(2.0).timeout

func start_rising():
	anim.play("Rising_up")

func _process(delta):
	if player_is_in:
		player.take_damage(1)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player = body
		player_is_in = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_is_in = false
