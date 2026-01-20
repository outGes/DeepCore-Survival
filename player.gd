extends CharacterBody2D

var SPEED = 300.0
var JUMP_VELOCITY = -450.0  
var JUMP_HOLD_MAX = 300  
var JUMP_HOLD_TIME_INCREMENT = 0.01  
var WALL_JUMP_X_SPEED = 400.0  
var WALL_JUMP_Y_SPEED = -500.0
var WALL_JUMP_DURATION = 2.0  
var ATTACK_ANIMATION_DURATION = 0.35
var ATTACK_DAMAGE = 40

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var MENU_SCENE = preload("res://Elements/menu.tscn")

var nearby_body = null
var is_near_body = false

@onready var animation_player = $AnimationPlayer
@onready var graphics = $Graphics
@onready var attack_trigger = $Graphics/AttackTrigger  

@onready var body_idle = $Graphics/Idle
@onready var body_run = $Graphics/Running
@onready var jump = $Graphics/Jump
@onready var fall = $Graphics/Falling
@onready var attack = $Graphics/Attack
@onready var die_anim = $Graphics/Dying
@onready var ready_to_jump = $Graphics/ReadyToJump


@onready var left_area = $WallDetector/Left
@onready var right_area = $WallDetector/Right

@onready var item_cost1 = $CanvasLayer/ItemCost1
@onready var item_cost2 = $CanvasLayer/ItemCost1
@onready var item_cost3 = $CanvasLayer/ItemCost1
@onready var character_stats = $CanvasLayer/GridContainer/CharacterStats

var items = [null, null, null]
var item_textures: Array:
	get:
		return [$CanvasLayer/Item, $CanvasLayer/Item2, $CanvasLayer/Item3]
		
var item_names: Array:
	get:
		return [$CanvasLayer/ItemName1, $CanvasLayer/ItemName2, $CanvasLayer/ItemName3]
var item_costs: Array:
	get:
		return [$CanvasLayer/ItemCost1, $CanvasLayer/ItemCost2, $CanvasLayer/ItemCost3]
		
var items_image: Texture2D = load("res://assets/Loot.png")

var is_attacking = false
var facing_right = true
var was_on_floor = true
var fall_timer = 0.0
var falling_threshold = 0.5
var is_falling_animation_played = false
var inventory_cost = 0

var is_touching_left_wall = false
var is_touching_right_wall = false
var can_wall_jump = true
var wall_jump_cooldown = 0.3
var wall_jump_timer = 0.0

var is_wall_jumping = false
var wall_jump_direction = 0  
var wall_jump_elapsed_time = 0.0
var wall_jump_initial_y_velocity = 0.0

var is_animation_locked = false 
var current_animation = "Idle"  
var health = 500
var max_health = 100000000
var collected_resources = 0
var inventory = [null, null, null] 
var is_alive = true

var jump_hold = 0 
var jump_hold_timer = 0.0

func _ready():
	switch_to_idle()
	animation_player.play("Idle")

	if not has_node("Camera2D"):
		var camera = Camera2D.new()
		camera.name = "Camera2D"
		camera.enabled = true
		camera.zoom = Vector2(0.5, 0.5)
		add_child(camera)

	setup_wall_detectors()

	if attack_trigger:
		attack_trigger.monitoring = false
		attack_trigger.monitorable = false
		attack_trigger.body_entered.connect(_on_attack_trigger_body_entered)

func lava_goes_up():
	pass

func setup_wall_detectors():
	if left_area:
		left_area.body_entered.connect(_on_left_wall_entered)
		left_area.body_exited.connect(_on_left_wall_exited)
	
	if right_area:
		right_area.body_entered.connect(_on_right_wall_entered)
		right_area.body_exited.connect(_on_right_wall_exited)

func _on_left_wall_entered(body):
	if body is TileMap:
		is_touching_left_wall = true

func _on_left_wall_exited(body):
	if body is TileMap:
		is_touching_left_wall = false

func _on_right_wall_entered(body):
	if body is TileMap:
		is_touching_right_wall = true

func _on_right_wall_exited(body):
	if body is TileMap:
		is_touching_right_wall = false

func move_canvas_with_camera():
	var camera_pos = $Camera2D.global_position
	var ui_offset = Vector2(100, 100)
	$CanvasLayer.offset = camera_pos + ui_offset

func _physics_process(delta):

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	if is_alive:
		if is_near_body:
			if Input.is_action_just_pressed("put_item"):
				put_item()
		
		update_stats()

		if is_attacking:
			velocity.x = move_toward(velocity.x, 0, SPEED * delta * 5)
			move_and_slide()

		if wall_jump_timer > 0:
			wall_jump_timer -= delta
			if wall_jump_timer <= 0:
				can_wall_jump = true

		if is_wall_jumping:
			wall_jump_elapsed_time += delta
			if wall_jump_elapsed_time >= WALL_JUMP_DURATION or is_on_floor():
				is_wall_jumping = false
				wall_jump_elapsed_time = 0.0
		
		var previously_on_floor = is_on_floor()
		var is_touching_wall = is_touching_left_wall or is_touching_right_wall

		if Input.is_action_just_pressed("jump") and is_touching_wall and not is_on_floor() and can_wall_jump and not is_attacking:
			if is_touching_left_wall:
				start_wall_jump(true)
			elif is_touching_right_wall:
				start_wall_jump(false)
			jump_hold = 0
			jump_hold_timer = 0.0

		if Input.is_action_just_pressed("attack") and not is_attacking and is_on_floor():
			perform_attack()
			return

		if not is_on_floor() and jump_hold > 0:
			jump_hold = 0
			jump_hold_timer = 0.0

		var direction = Input.get_axis("ui_left", "ui_right")

		if not is_wall_jumping:
			if direction != 0:
				velocity.x = direction * SPEED
				if is_on_floor() and current_animation != "Run animation":
					play_animation("Run animation")
				if direction > 0 and not facing_right:
					graphics.scale.x = 1
					facing_right = true
				elif direction < 0 and facing_right:
					graphics.scale.x = -1
					facing_right = false
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				if is_on_floor() and current_animation != "Idle":
					play_animation("Idle")
		else:
			velocity.x = wall_jump_direction * WALL_JUMP_X_SPEED
			velocity.y += gravity * delta * 0.5

		if not is_on_floor() and not is_attacking:
			if is_wall_jumping:
				if current_animation != "Jump":
					play_animation("Jump")
				fall_timer = 0.0
				is_falling_animation_played = false
			elif velocity.y < 0:
				if current_animation != "Jump":
					play_animation("Jump")
				fall_timer = 0.0
				is_falling_animation_played = false
			else:
				fall_timer += delta
				if fall_timer >= falling_threshold and not is_falling_animation_played:
					if current_animation != "Falling":
						play_animation("Falling")
					is_falling_animation_played = true
			
		if Input.is_action_pressed("jump") and is_on_floor() and not is_attacking:
			velocity.x = 0
			switch_to_ready_to_jump()
			jump_hold_timer += delta
			var intervals = int(jump_hold_timer / JUMP_HOLD_TIME_INCREMENT)
			if intervals > 0:
				jump_hold = min(jump_hold + intervals, JUMP_HOLD_MAX)
				jump_hold_timer = fmod(jump_hold_timer, JUMP_HOLD_TIME_INCREMENT)

		if Input.is_action_just_released("jump") and is_on_floor() and not is_attacking:
			velocity.y = JUMP_VELOCITY - jump_hold
			play_animation("Jump")
			fall_timer = 0.0
			is_falling_animation_played = false
			can_wall_jump = true
			is_wall_jumping = false
			jump_hold = 0
			jump_hold_timer = 0.0

		if is_on_floor() and not previously_on_floor and not is_attacking:
			fall_timer = 0.0
			is_falling_animation_played = false
			can_wall_jump = true
			is_wall_jumping = false
			jump_hold = 0
			jump_hold_timer = 0.0
			if abs(velocity.x) > 0:
				play_animation("Run animation")
			else:
				play_animation("Idle")
		
		was_on_floor = is_on_floor()
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * delta * 2)
		jump_hold = 0
		jump_hold_timer = 0.0
	
	move_and_slide()

func start_wall_jump(from_left_wall: bool):
	if from_left_wall:
		wall_jump_direction = 1
		velocity = Vector2(WALL_JUMP_X_SPEED, WALL_JUMP_Y_SPEED)
		graphics.scale.x = 1
		facing_right = true
	else:
		wall_jump_direction = -1
		velocity = Vector2(-WALL_JUMP_X_SPEED, WALL_JUMP_Y_SPEED)
		graphics.scale.x = -1
		facing_right = false
	
	is_wall_jumping = true
	wall_jump_elapsed_time = 0.0
	wall_jump_initial_y_velocity = JUMP_VELOCITY
	can_wall_jump = false
	wall_jump_timer = wall_jump_cooldown
	play_animation("Jump")
	fall_timer = 0.0
	is_falling_animation_played = false

func perform_attack():
	is_attacking = true
	switch_to_attack()
	play_animation("Attack")
	jump_hold = 0
	jump_hold_timer = 0.0
	if attack_trigger:
		attack_trigger.monitoring = true
		attack_trigger.monitorable = true
	await get_tree().create_timer(ATTACK_ANIMATION_DURATION).timeout
	if attack_trigger:
		attack_trigger.monitoring = false
		attack_trigger.monitorable = false
	is_attacking = false
	update_animation_after_attack()

func _on_attack_trigger_body_entered(body):
	if body is CharacterBody2D and body.has_method("take_damage"):
		var destroyed = body.take_damage(ATTACK_DAMAGE)

func update_animation_after_attack():
	if not is_on_floor():
		if is_wall_jumping:
			play_animation("Jump")
		elif velocity.y < 0:
			play_animation("Jump")
		else:
			if fall_timer >= falling_threshold:
				play_animation("Falling")
			else:
				play_animation("Jump")
	elif abs(velocity.x) > 0:
		play_animation("Run animation")
	else:
		play_animation("Idle")

func play_animation(anim_name: String):
	if is_attacking and anim_name != "Attack":
		return
	match anim_name:
		"Idle":
			switch_to_idle()
		"Run animation":
			switch_to_run()
		"Jump":
			switch_to_jump()
		"Falling":
			switch_to_fall()
		"Attack":
			switch_to_attack()
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)
		current_animation = anim_name

func take_damage(damage_amount: int):
	health -= damage_amount
	health = max(0, health)
	if health <= 0:
		die()

func die():
	is_alive = false
	switch_to_die()
	play_animation("Dying")
	jump_hold = 0
	jump_hold_timer = 0.0

func take_loot(loot):
	for i in inventory:
		if i == null:
			i == loot
			break

func hide_graphic():
	for node in graphics.get_children():
		node.visible = false
		
func switch_to_idle():
	hide_graphic()
	body_idle.visible = true

func switch_to_run():
	hide_graphic()
	body_run.visible = true

func switch_to_jump():
	hide_graphic()
	jump.visible = true
	fall_timer = 0.0
	is_falling_animation_played = false

func switch_to_fall():
	hide_graphic()
	fall.visible = true
	
func switch_to_attack():
	hide_graphic()
	attack.visible = true

func switch_to_die():
	hide_graphic()
	die_anim.visible = true

func switch_to_ready_to_jump():
	hide_graphic()
	ready_to_jump.visible = true

func _on_body_area_body_entered(body):
	if body.has_method("accept_item"):
		if !is_item_textures_empty():
			body.create_text()
		nearby_body = body
		is_near_body = true
		return
	if body is CharacterBody2D and body.has_method("be_raised"):
		take_item(body)
			
func _on_body_area_body_exited(body):
	if nearby_body == body:
		nearby_body = null
		is_near_body = false
		body.delete_text()

func take_item(body):
	for i in range(len(item_textures)):
		var slot = item_textures[i]
		if slot.texture:
			continue
		var item = body.be_raised()
		items[i] = item
		item_names[i].text = create_item_name(item.type, item.frame)
		item_costs[i].text = "$%.1d"%[item.cost]
		slot.texture = item.texture
		inventory_cost += item.cost
		change_stats(item.type, item.frame, 1)
		break
	
func put_item():
	for i in range(len(item_textures)):
		if items[i]:
			var item = items[i]
			change_stats(item.type, item.frame, -1)
			item_textures[i].texture = null
			item_names[i].text = ""
			item_costs[i].text = ""
			collected_resources += item.cost
			inventory_cost -= item.cost
			items[i] = null
			return

func change_stats(item_type, item_frame, is_additional_stats):
	match item_type:
			"Belt":
				JUMP_VELOCITY -= (50 * (item_frame + 1)) * is_additional_stats
			"Boot":
				SPEED += (50 * (item_frame + 1)) * is_additional_stats
			"Glove":
				ATTACK_DAMAGE += (30 * (item_frame + 1)) * is_additional_stats 
			"Helmet":
				if is_additional_stats == 1:
					health *= ((item_frame + 2))
				else:
					health = health/(item_frame + 2)

func _on_menu_button_pressed():
	var menu_instance = MENU_SCENE.instantiate()
	var current_scene = get_tree().current_scene
	current_scene.queue_free()
	get_tree().root.add_child(menu_instance)
	get_tree().current_scene = menu_instance
				
func is_item_textures_empty():
	for slot in item_textures:
		if slot.texture:
			return false
	return true

func make_region(item_num, frame_width, frame_height):
	if item_num == 0:
		return Rect2i(0, 0, frame_width, frame_height)
	if item_num == 1:
		return Rect2i(frame_width, 0, frame_width, frame_height)
	if item_num == 2:
		return Rect2i(frame_width*2, 0, frame_width, frame_height)

func update_stats():
	character_stats.text = "Скорость: %.1d\nВысота прыжка: %.1d\nУрон атаки: %d" % [
		SPEED, 
		abs(JUMP_VELOCITY),
		ATTACK_DAMAGE] 
		
func create_item_name(item_type, frame):
	var word1 = ""
	var word2 = ""
	match item_type:
		"Boot":
			word2 = "ботинок"
		"Belt":
			word2 = "пояс"
		"Helmet":
			word2 = "шлем"
		"Glove":
			word2 = "перчатка"
	if item_type != "Glove":
		match frame:
			0:
				word1 = "Обычный"
			1:
				word1 = "Железный"
			2:
				word1 = "Золотой"
	else:
		match frame:
			0:
				word1 = "Обычная"
			1:
				word1 = "Железная"
			2:
				word1 = "Золотая"
	return word1 + "\n " + word2
