extends Node2D

@onready var tile_map = $TileMap
const CHEST_SCENE = preload("res://Elements/chest.tscn")
const RECT_SCENE = preload("res://Elements/debug_spawn_zones.tscn")
const ENEMY_SCENE = preload("res://Elements/enemy.tscn")
const GAS_SCENE = preload("res://Elements/gas_cloud.tscn")
const FAKE_GROUND_SCENE = preload("res://Elements/fake_ground.tscn")

var available_caves = {
	Vector2i(0,0): [true, true, false, false],
	Vector2i(1,0): [false, false, true, true],
	Vector2i(2,0): [true, false, false, true],
	Vector2i(0,1): [true, false, true, false],
	Vector2i(1,1): [false, true, true, false],
	Vector2i(2,1): [false, true, false, true],
	Vector2i(0,2): [true, true, false, true],
	Vector2i(1,2): [false, true, true, true],
	Vector2i(2,2): [true, true, true, false],
	Vector2i(0,3): [true, false, true, true],
	Vector2i(1,3): [true, true, true, true],
	Vector2i(2,3): [false, true, false, false]
}

var finish_caves = {
	Vector2i(0, 4): [true, false, false, false],
	Vector2i(1, 4): [false, false, false, true],
	Vector2i(2, 4): [false, true, false, false],
	Vector2i(0, 5): [false, false, true, false],
}

var chest_spawn_zones = {
	Vector2i(0, 0): [100, 100, 50, 50],
	Vector2i(1, 0): null,
	Vector2i(2, 0): [ 0, 100, 50, 50 ],
	Vector2i(0, 1): [0, 100, 50, 50],
	Vector2i(1, 1): [ 450, 100, 50, 50],
	Vector2i(2, 1): [ 500, 100,  50, 50 ],
	Vector2i(0, 2): [ 50, 100,  50, 50 ],
	Vector2i(1, 2): [ 600, 100,  50, 50 ],
	Vector2i(2, 2): [ 50, 100,  50, 50 ],
	Vector2i(0, 3): [ 0, 100,  50, 50 ],
	Vector2i(1, 3): [ 0, 100,  50, 50 ],
	Vector2i(2, 3): null,
	Vector2i(0, 4): null,
	Vector2i(1, 4): null,  
	Vector2i(2, 4): null,  
	Vector2i(0, 5): null
	}
	
var enemy_spawn_zones = {
	Vector2i(0, 0): [500, 100, 50, 50],
	Vector2i(1, 0): null,
	Vector2i(2, 0): [ 100, 100, 50, 50 ],
	Vector2i(0, 1): [100, 100, 50, 50],
	Vector2i(1, 1): [ 560, 100, 50, 50],
	Vector2i(2, 1): [ 600, 100,  50, 50 ],
	Vector2i(0, 2): [ 520, 100,  50, 50 ],
	Vector2i(1, 2): [ 580, 100,  50, 50 ],
	Vector2i(2, 2): [ 480, 100,  50, 50 ],
	Vector2i(0, 3): [ 100, 100,  50, 50 ],
	Vector2i(1, 3): [ 480, 100,  50, 50 ],
	Vector2i(2, 3): null,
	Vector2i(0, 4): null,
	Vector2i(1, 4): null,  
	Vector2i(2, 4): null,  
	Vector2i(0, 5): null
	} 

var gas_spawn_zones = {
	Vector2i(0, 0): [100, 100, 50, 50],
	Vector2i(1, 0): null,
	Vector2i(2, 0): [ 50, 100, 50, 50 ],
	Vector2i(0, 1): [50, 100, 50, 50],
	Vector2i(1, 1): [ 450, 100, 50, 50],
	Vector2i(2, 1): [ 450, 100,  50, 50 ],
	Vector2i(0, 2): [ 50, 100,  50, 50 ],
	Vector2i(1, 2): [ 450, 100,  50, 50 ],
	Vector2i(2, 2): [ 50, 100,  50, 50 ],
	Vector2i(0, 3): [ 100, 100,  50, 50 ],
	Vector2i(1, 3): [ 50, 100,  50, 50 ],
	Vector2i(2, 3): null,
	Vector2i(0, 4): null,
	Vector2i(1, 4): null,  
	Vector2i(2, 4): null,  
	Vector2i(0, 5): null
	}

var fake_ground_spawn_zones = {
	Vector2i(0, 0): null,
	Vector2i(1, 0): [340, 360, 50, 50],
	Vector2i(2, 0): [300, 360, 50, 50],
	Vector2i(0, 1): null,
	Vector2i(1, 1): null,
	Vector2i(2, 1): [370, 360, 50, 50],
	Vector2i(0, 2): [340, 400, 50, 50],
	Vector2i(1, 2): [370, 380, 50, 50],
	Vector2i(2, 2): null,
	Vector2i(0, 3): [340, 350, 50, 50],
	Vector2i(1, 3): [320, 360, 50, 50],
	Vector2i(2, 3): null,
	Vector2i(0, 4): null,
	Vector2i(1, 4): null,  
	Vector2i(2, 4): null,  
	Vector2i(0, 5): null
	}
	
var existed_caves = {}
var coordinates_for_next_caves = []
var max_caves = 150

const TILE_WIDTH = 700
const TILE_HEIGHT = 345

var min_chests = 10
var max_chests = 20
var chests_created = 0
var max_spawn_attempts = 200

var dead_end_caves = []

const ROOM_WIDTH = 10
const ROOM_HEIGHT = 8

func _ready():	
	generate_dungeon()
	spawn_chests()
	spawn_enemies()
	spawn_gas()

func generate_dungeon():
	var start_cave = Vector2i(2, 3)
	var start_pos = Vector2i(0, 0)
	tile_map.set_cell(0, start_pos, 0, start_cave)
	existed_caves[start_pos] = start_cave
	add_next_caves_from_exits(start_cave, start_pos)
	var caves_generated = 1
	while coordinates_for_next_caves.size() > 0 and caves_generated < max_caves:
		var next_pos = coordinates_for_next_caves[0]
		spawn_random_cave(next_pos)
		coordinates_for_next_caves.remove_at(0)
		caves_generated += 1
	close_dead_ends()

func spawn_random_cave(grid_pos):
	if existed_caves.has(grid_pos):
		return
	var required_exits = calculate_required_exits(grid_pos)
	var forbidden_exits = calculate_forbidden_exits(grid_pos)
	if grid_pos.y == 0:
		forbidden_exits[2] = 1
	var selected_cave = pick_compatible_cave(required_exits, forbidden_exits)
	if selected_cave != null:
		tile_map.set_cell(0, grid_pos, 0, selected_cave)
		existed_caves[grid_pos] = selected_cave
		add_next_caves_from_exits(selected_cave, grid_pos)

func close_dead_ends():
	var dead_end_positions = find_dead_end_positions()
	for dead_end_pos in dead_end_positions:
		var direction = dead_end_pos[0]
		var grid_pos = dead_end_pos[1]
		var finish_cave = pick_finish_cave_for_direction(direction)
		if finish_cave != null:
			var finish_pos = grid_pos + get_direction_vector(direction)
			if not existed_caves.has(finish_pos):
				tile_map.set_cell(0, finish_pos, 0, finish_cave)
				existed_caves[finish_pos] = finish_cave
				if not dead_end_caves.has(finish_pos):
					dead_end_caves.append(finish_pos)

func is_valid_chest_position(cell: Vector2i) -> bool:
	var tile_data = tile_map.get_cell_tile_data(0, cell)
	if not tile_data:
		return false
	if not is_accessible_position(cell):
		return false
	if is_too_close_to_other_chests_by_cell(cell):
		return false
	return true

func is_accessible_position(cell: Vector2i) -> bool:
	var directions = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1),
	]
	var accessible_sides = 0
	for dir in directions:
		var check_cell = cell + dir
		var tile_data = tile_map.get_cell_tile_data(0, check_cell)
		if tile_data:
			accessible_sides += 1
	return accessible_sides >= 1

func is_too_close_to_other_chests_by_cell(cell: Vector2i) -> bool:
	var min_distance_cells = 2
	var world_pos = tile_map.map_to_local(cell)
	for child in get_children():
		if child is Node2D and child.name.begins_with("Chest"):
			var distance = world_pos.distance_to(child.position)
			var distance_in_cells = distance / TILE_WIDTH
			if distance_in_cells < min_distance_cells:
				return true
	return false

func calculate_required_exits(grid_pos):
	var required_exits = [0, 0, 0, 0]
	var directions = [
		Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
	]
	for i in range(4):
		var neighbor_pos = grid_pos + directions[i]
		if existed_caves.has(neighbor_pos):
			var neighbor_cave = existed_caves[neighbor_pos]
			if available_caves[neighbor_cave][get_opposite_direction(i)]:
				required_exits[i] = 1
	return required_exits

func calculate_forbidden_exits(grid_pos):
	var forbidden_exits = [0, 0, 0, 0]
	var directions = [
		Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
	]
	for i in range(4):
		var neighbor_pos = grid_pos + directions[i]
		if existed_caves.has(neighbor_pos):
			var neighbor_cave = existed_caves[neighbor_pos]
			if not available_caves[neighbor_cave][get_opposite_direction(i)]:
				forbidden_exits[i] = 1
	return forbidden_exits

func pick_compatible_cave(required_exits, forbidden_exits):
	var compatible_caves = []
	for cave_coords in available_caves:
		if cave_coords == Vector2i(2, 3):
			continue
		var cave_exits = available_caves[cave_coords]
		var is_compatible = true
		for i in range(4):
			if required_exits[i] == 1 and not cave_exits[i]:
				is_compatible = false
				break
		if is_compatible:
			for i in range(4):
				if forbidden_exits[i] == 1 and cave_exits[i]:
					is_compatible = false
					break
		if is_compatible:
			compatible_caves.append(cave_coords)
	return compatible_caves.pick_random() if not compatible_caves.is_empty() else null

func add_next_caves_from_exits(cave, grid_pos):
	var exits = available_caves[cave]
	var directions = [
		Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
	]
	for i in range(4):
		if exits[i]:
			var next_pos = grid_pos + directions[i]
			if next_pos.y >= 0:
				if not existed_caves.has(next_pos) and not coordinates_for_next_caves.has(next_pos):
					coordinates_for_next_caves.append(next_pos)

func find_dead_end_positions():
	var dead_ends = []
	for grid_pos in existed_caves:
		var cave = existed_caves[grid_pos]
		var cave_exits = available_caves[cave]
		for direction in range(4):
			if cave_exits[direction]:
				var check_pos = grid_pos + get_direction_vector(direction)
				if not existed_caves.has(check_pos):
					dead_ends.append([direction, grid_pos])
	return dead_ends

func pick_finish_cave_for_direction(direction):
	for finish_cave in finish_caves:
		var exits = finish_caves[finish_cave]
		if exits[direction]:
			var true_count = 0
			for exit in exits:
				if exit:
					true_count += 1
			if true_count == 1:
				return finish_cave
	return null

func get_direction_vector(direction):
	match direction:
		0: return Vector2i(-1, 0)
		1: return Vector2i(1, 0)
		2: return Vector2i(0, -1)
		3: return Vector2i(0, 1)
	return Vector2i.ZERO

func get_opposite_direction(direction):
	match direction:
		0: return 1
		1: return 0
		2: return 3
		3: return 2
	return -1

func spawn_chests():
	var cave_with_chests = set_random_cave_for_spawn()
	for cave in cave_with_chests:
		var chest_zone = chest_spawn_zones[existed_caves[cave]]
		var chest = CHEST_SCENE.instantiate()
		add_child(chest)
		var x = cave.x * 700 + chest_zone[0]
		var y = cave.y * 345 + 200
		chest.position = Vector2(x, y)
		chest.scale.x = 0.2
		chest.scale.y = 0.2
	
func spawn_enemies():
	var cave_with_enemies = set_random_cave_for_spawn()
	for cave in cave_with_enemies:
		var enemy_zone = enemy_spawn_zones[existed_caves[cave]]
		var enemy = ENEMY_SCENE.instantiate()
		add_child(enemy)
		if !enemy_zone:
			continue
		var x = cave.x * 700 + enemy_zone[0]
		var y = cave.y * 345 + 250
		enemy.position = Vector2(x, y)
		enemy.scale.x = 0.07
		enemy.scale.y = 0.07

func spawn_gas():
	var cave_with_gas = set_random_cave_for_spawn()
	for cave in cave_with_gas:
		var gas_zone = gas_spawn_zones[existed_caves[cave]]
		if !gas_zone:
			continue
		var gas = GAS_SCENE.instantiate()
		add_child(gas)
		var x = cave.x * 700 + gas_zone[0]
		var y = cave.y * 345 + 220
		gas.position = Vector2(x, y)

func spawn_fake_ground():
	var cave_with_fake_ground = set_random_cave_for_spawn()
	for cave in existed_caves:
		var fake_ground_zone = fake_ground_spawn_zones[existed_caves[cave]]
		if !fake_ground_zone:
			continue
		var fake_ground = FAKE_GROUND_SCENE.instantiate()
		add_child(fake_ground)
		var x = cave.x * 700 + fake_ground_zone[0]
		var y = cave.y * 345 + fake_ground_zone[1]
		fake_ground.position = Vector2(x, y)
		fake_ground.scale.x = 0.25
		fake_ground.scale.y = 0.25

func set_random_cave_for_spawn():
	var temp_dict = existed_caves.duplicate()
	for cave in existed_caves:
		if chest_spawn_zones[existed_caves[cave]] == null:
			temp_dict.erase(cave)
	var cave_coords = temp_dict.keys()
	cave_coords.shuffle()
	return cave_coords.slice(0, len(cave_coords)/2)
