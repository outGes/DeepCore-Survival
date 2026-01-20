extends CharacterBody2D

@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D
@onready var text = $Label

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var is_on_ground = false
var items_inside = []
var max_items = 10

func _ready():
	z_index = 1000
	add_to_group("box")
	if sprite:
		sprite.modulate = Color(0.8, 0.6, 0.4)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
		is_on_ground = false
	else:
		velocity.y = 0
		is_on_ground = true
		if is_on_ground:
			velocity.x = 0
	move_and_slide()

func accept_item(item_data: Dictionary) -> bool:
	if items_inside.size() >= max_items:
		return false
	items_inside.append(item_data)
	show_item_accepted_effect()
	update_box_appearance()
	return true

func show_item_accepted_effect():
	if sprite:
		var original_color = sprite.modulate
		sprite.modulate = Color(0.5, 1.0, 0.5)
		await get_tree().create_timer(0.3).timeout
		sprite.modulate = original_color

func update_box_appearance():
	var fill_percentage = float(items_inside.size()) / float(max_items)
	if sprite:
		var red = lerp(0.8, 0.3, fill_percentage)
		var green = lerp(0.6, 0.8, fill_percentage)
		var blue = lerp(0.4, 0.3, fill_percentage)
		sprite.modulate = Color(red, green, blue)

func get_box_contents() -> Array:
	return items_inside.duplicate()

func clear_box() -> Array:
	var contents = items_inside.duplicate()
	items_inside.clear()
	update_box_appearance()
	return contents

func get_item_count() -> int:
	return items_inside.size()

func is_full() -> bool:
	return items_inside.size() >= max_items

func is_empty() -> bool:
	return items_inside.size() == 0

func be_raised(raiser):
	pass

func create_text():
	text.text = "Нажмите F для сброса\nпредмета в коробку"

func delete_text():
	text.text = ""

func transfer_items_to_player(player, count: int = -1) -> Array:
	if count == -1 or count > items_inside.size():
		count = items_inside.size()
	var transferred_items = []
	for i in range(count):
		if items_inside.size() > 0:
			var item = items_inside.pop_front()
			transferred_items.append(item)
	update_box_appearance()
	return transferred_items
