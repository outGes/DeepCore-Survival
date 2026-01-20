extends CharacterBody2D

@onready var sprite = $Sprite2D

const LOOT_SCENE = preload("res://Elements/loot.tscn")

var health = 100
var is_open = false
var player_in_range = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var has_stopped_falling = false

func _ready():
	if sprite:
		sprite.frame = 0

func _physics_process(delta):
	if is_open or has_stopped_falling:
		return
	
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
		has_stopped_falling = true
	
	move_and_slide()

func _on_player_entered(body):
	if (body.name == "Player" or body.is_in_group("player")) and not is_open and has_stopped_falling:
		player_in_range = true

func _on_player_exited(body):
	if (body.name == "Player" or body.is_in_group("player")):
		player_in_range = false
		
func take_damage(attack_damage):
	health -= attack_damage
	if health <= 0:
		destroy()
		return true
	return false

func destroy():
	await get_tree().create_timer(0.2).timeout
	queue_free()
	spawn_loot()

func spawn_loot():
	var loot_instance = LOOT_SCENE.instantiate()
	get_parent().add_child(loot_instance)
	loot_instance.position = self.position
	loot_instance.position.x += 50
