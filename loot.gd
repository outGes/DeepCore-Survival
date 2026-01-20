extends CharacterBody2D

@onready var sprite = $Sprite2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const RISE_DURATION = 0.01
const RISE_VELOCITY = -300.0

var item_cost = 0
var is_appearing = false
var rise_timer = 0.0

var loots_table = {
	"Belt": preload("res://assets/belt.png"),
	"Boot": preload("res://assets/Boots.png"),
	"Glove":preload("res://assets/Graves.png"),
	"Helmet": preload("res://assets/helmets.png")	
}
var item_type = ""

class Loot:
	var type: String
	var texture: Texture2D
	var cost: int
	var frame: int
	
	func _init(item_type: String, item_cost:int, texture_frame:int):
		type = item_type
		cost = item_cost
		frame = texture_frame

var frame_probabilities = {
	0: 50,
	1: 35,
	2: 15
}

func _ready():
	var random_key = loots_table.keys()[randi() % loots_table.size()]
	sprite.texture = loots_table[random_key]
	item_type = random_key
	split_texture()
	set_random_frame()
	appear()

func _physics_process(delta: float) -> void:
	if is_appearing:
		rise_timer += delta
		if rise_timer < RISE_DURATION:
			velocity.y = RISE_VELOCITY
		else:
			if not is_on_floor():
				velocity += get_gravity() * delta
			else:
				is_appearing = false
	else:
		if not is_on_floor():
			velocity += get_gravity() * delta
	move_and_slide()

func appear():
	is_appearing = true
	rise_timer = 0.0
	velocity.y = RISE_VELOCITY

func set_random_frame():
	var weighted_frames = []
	for frame in frame_probabilities:
		var probability = frame_probabilities[frame]
		for i in range(probability):
			weighted_frames.append(frame)
	var random_index = randi() % weighted_frames.size()
	var selected_frame = weighted_frames[random_index]
	sprite.frame = selected_frame
	set_cost_based_on_frame(selected_frame)

func be_raised():
	queue_free()
	var new_loot = Loot.new(item_type, item_cost, sprite.frame)
	new_loot.texture = create_new_atlas()
	return new_loot

func set_cost_based_on_frame(frame: int):
	match frame:
		0:
			item_cost = 100
		1:
			item_cost = 200
		2:
			item_cost = 500
		_:
			item_cost = 0

func create_new_atlas():
	var atlas_texture = AtlasTexture.new()
	atlas_texture.atlas = sprite.texture
	var texture_width = sprite.texture.get_width()
	var frame_width = texture_width / 3
	var frame_height = sprite.texture.get_height()
	var current_frame = sprite.frame
	atlas_texture.region = Rect2(current_frame * frame_width, 0, frame_width, frame_height)
	return atlas_texture
	
func split_texture():
	var texture_width = sprite.texture.get_width()
	var frame_width = texture_width / 3
	sprite.region_rect = Rect2(0, 0, frame_width, sprite.texture.get_height())
	sprite.region_rect = Rect2(frame_width, 0, frame_width, sprite.texture.get_height())
	sprite.region_rect = Rect2(frame_width * 2, 0, frame_width, sprite.texture.get_height())
