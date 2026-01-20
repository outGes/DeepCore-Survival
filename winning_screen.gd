extends CanvasLayer

@onready var text = $VBoxContainer/Label
@onready var button = $VBoxContainer/Button
var all_items_cost = 0

func _ready() -> void:
	all_items_cost = Global.all_items_cost
	text.text = "Вы успешно покинули подземелье.\nВы заработали: %d"%[all_items_cost]
	button.text = "Вернуться меню"

func _process(delta: float) -> void:
	pass

func _on_button_pressed() -> void:
	for node in get_children():
		node.queue_free()
	get_tree().change_scene_to_file("res://Elements/menu.tscn")
