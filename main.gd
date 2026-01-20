extends Node2D


@onready var resourses_label = $CanvasLayer/Control2/TopBar/ResourcesLabel
@onready var timer_label = $CanvasLayer/Control2/TopBar/TimerLabel
@onready var health_label = $CanvasLayer/Control2/TopBar/HBoxContainer/Health
@onready var timer = $Timer
@onready var exit_text = $ExitArea/ExitText
@onready var background = $BackGround
var LAVA_SCENE = preload("res://Elements/poison_gas.tscn")
var MENU_SCENE = preload("res://Elements/menu.tscn")
var WINNING_SCENE = preload("res://winning_screen.tscn")
var cost = 0

var restart_button = null
var is_game_over = false
var lava = null
var is_player_near_exit = false

func _ready():
	exit_text.z_index = 1000
	await get_tree().create_timer(0.1).timeout
	spawn_player_in_start_cave()
	create_lava()
	

	timer.start()
	

	timer.timeout.connect(_on_timer_timeout)

func _physics_process(delta):
	if is_player_near_exit:
		leave_game()
		
	hud_update()
	

	check_game_state()
	
func create_lava():
	lava = LAVA_SCENE.instantiate()
	add_child(lava)
	lava.position = Vector2(0, 20000)

func hud_update():
	var player = find_child("Player")
	
	if player and is_instance_valid(player):
		resourses_label.text = "Стоимость собранных предметов: " + str(player.collected_resources)
		health_label.text = str(player.health)
	else:
		resourses_label.text = "Стоимость собранных предметов: 0"
		health_label.text = "0"
		if not is_game_over:
			show_restart_button()
	
	timer_label.text = str(format_time(timer.time_left))

func check_game_state():
	var player = find_child("Player")
	
	if player and !player.is_alive and not is_game_over:
		is_game_over = true
		show_restart_button()
	
	if timer.time_left <= 0 and not is_game_over:
		_on_timer_timeout()

func show_restart_button():
	if restart_button and is_instance_valid(restart_button):
		return 
	
	

	var canvas = CanvasLayer.new()
	canvas.layer = 100  
	canvas.name = "RestartCanvas"
	

	restart_button = Button.new()
	restart_button.text = "НАЗАД В МЕНЮ"
	restart_button.custom_minimum_size = Vector2(300, 60)
	

	var screen_size = get_viewport().get_visible_rect().size
	restart_button.position = (screen_size / 2) - Vector2(150, -150)
	

	restart_button.disabled = false
	restart_button.visible = true
	restart_button.mouse_filter = Control.MOUSE_FILTER_STOP
	restart_button.focus_mode = Control.FOCUS_ALL
	

	restart_button.add_theme_font_size_override("font_size", 24)
	restart_button.add_theme_color_override("font_color", Color.WHITE)
	restart_button.add_theme_stylebox_override("normal", create_button_style(Color(0.8, 0.2, 0.2)))
	restart_button.add_theme_stylebox_override("hover", create_button_style(Color(0.9, 0.3, 0.3)))
	restart_button.add_theme_stylebox_override("pressed", create_button_style(Color(0.7, 0.1, 0.1)))
	

	restart_button.pressed.connect(_on_restart_button_pressed)
	

	canvas.add_child(restart_button)
	

	add_child(canvas)
	

	restart_button.grab_focus()
	


func create_button_style(color: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_right = 10
	style.corner_radius_bottom_left = 10
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 1, 0.5)
	return style

func _on_restart_button_pressed():


	if restart_button:
		restart_button.text = "ПЕРЕЗАГРУЗКА..."
		restart_button.disabled = true
	

	await get_tree().create_timer(0.5).timeout
	var current_scene = get_tree().current_scene

	get_tree().change_scene_to_file("res://Elements/menu.tscn")
	
	

func _on_timer_timeout():
	lava.start_rising()

func spawn_player_in_start_cave():
	var player = find_child("Player")
	var world_gen = find_child("WorldGenerator")
	
	if player and world_gen:
		var tile_map = world_gen.find_child("TileMap")
		if tile_map:
	
			var start_cave_grid_pos = Vector2i(0, 0)
			

			var room_size = Vector2i(10, 8)
			

			var center_cell_x = start_cave_grid_pos.x * room_size.x + room_size.x / 2
			var center_cell_y = start_cave_grid_pos.y * room_size.y + room_size.y / 2
			var center_cell = Vector2i(center_cell_x, center_cell_y)
			

			var world_pos = tile_map.map_to_local(center_cell)
			
			player.position = Vector2(350, 150)
			player.z_index = 10
			

			setup_player_camera(player)

func setup_player_camera(player):
	if not player.has_node("Camera2D"):
		var camera = Camera2D.new()
		camera.name = "Camera2D"
		camera.enabled = true
		camera.zoom = Vector2(0.3, 0.3)
		player.add_child(camera)

func format_time(seconds):
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]

func _input(event):
	if event.is_action_pressed("restart") and is_game_over:
		_on_restart_button_pressed()

func leave_game():
	if Input.is_action_just_pressed("leave"):
		var player = find_child("Player")
		if player:

			Global.all_items_cost = player.collected_resources + player.inventory_cost

			

			get_tree().change_scene_to_file("res://winning_screen.tscn")
		
		
		
func _on_exit_area_body_entered(body: Node2D) -> void:
	if body.name == "Player" and timer.is_stopped():
		is_player_near_exit = true
		exit_text.text = "Нажмите Enter, \n чтобы уйти"
		



func _on_exit_area_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		is_player_near_exit = false
		exit_text.text = " "
