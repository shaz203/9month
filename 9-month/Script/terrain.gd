extends TileMapLayer

@export var world_width = 1000
@export var ground_height = 150
@export var world_height = 200

@export var player_scene:PackedScene

var player_start_positrion
var boss_entrance_position

var ground_up = []
var cave_up = []

var dirt_tile = Vector2i(2, 0)
var stone_tile = Vector2i(3, 0)
var stone_tile1 = Vector2i(2,1)

var platform_tile = Vector2i(0, 0)
var min_platform_length = 5
var max_platform_length = 20
var numberplatform = 5
var min_plat_height = 20
var max_plat_height = 25
var platform_depth = 2
var checker= []

var cave_height = 30
var cave_begin = 70
var min_cave_height = -1
var max_cave_height = 1
var min_cave_depth = cave_begin - 10
var max_cave_depth = cave_begin + 10

var number_of_chambers = 8
var min_chamber_width = 15
var max_chamber_width = 125
var min_chamber_height = 15
var max_chamber_height = 20

var number_of_branch = 10
var branch_width = 30
var branch_length = 200
var min_branch_height = 1
var max_branch_height = 2
var min_branch_stop =50
var max_branch_stop = 80
var flat_length = 20
var movement_counter = 0



func _ready() -> void:
	generate_terrain()
	generate_platform()
	generate_caves()
	#generate_chamber()
	generate_branch()
	generate_points()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("look_up"):
			var player_pixel_position = to_global(map_to_local(player_start_positrion))
			print(player_pixel_position)

func generate_terrain():
	var previous_height = ground_height
	
	for x in range(world_width):
		var grass_choice = randi_range(0,1)
		var change = randi_range(-1, 1)
		var random_height = previous_height + change
		ground_up.append(random_height)
		set_cell(Vector2i(x,random_height),0,Vector2i(grass_choice,0))
		for y in range(random_height + 1, random_height+world_height):
			var stone_choice = randi_range(0,1)
			if  y < random_height+8:
				set_cell(Vector2i(x, y), 0, dirt_tile)
			else:
				if stone_choice ==1:
					set_cell(Vector2i(x, y), 0, stone_tile)
				else: 
					set_cell(Vector2i(x,y),0,stone_tile1)
		previous_height = random_height

func generate_platform():
	for i in range(numberplatform):
		var platfrom_length = randi_range(min_platform_length,max_platform_length)
		var platform_start = randi_range(0,world_width-platfrom_length)
		var height = ground_up[platform_start] - randi_range(min_plat_height,max_plat_height)
		var overlays = false
		
		for x in range(platfrom_length):
			var platform_x = platform_start + x
			if platform_x in checker:
				overlays = true
				break
		if overlays:
				continue  
		
		for x in range(platfrom_length):
			var platform_x = platform_start + x
			checker.append(platform_x)
			set_cell(Vector2i(platform_x,height),0,platform_tile)
			for y in range(1,platform_depth+1):
				set_cell(Vector2i(platform_x, height + y), 0, dirt_tile)
	 
func generate_caves():
	var previous_height = cave_begin
	for x in range(world_width):
		var change = randi_range(min_cave_height, max_cave_height)
		var random_height = previous_height + change
		random_height = clamp(random_height,min_cave_depth,max_cave_depth)
		cave_up.append(random_height)
		for y in range(cave_height):
			var final_depth=ground_up[x]+random_height+y
			var cell_position = Vector2i(x, final_depth)
			if get_cell_source_id(cell_position) == 0:
				erase_cell(cell_position)
		previous_height = random_height
			   
func generate_chamber():
	for i in range(number_of_chambers):
		var chamber_x = randi_range(0,world_width - max_chamber_width)
		var chamber_y = ground_up[chamber_x] + cave_up[chamber_x]
		var chamber_width = randi_range(min_chamber_width,max_chamber_width)
		var chamber_height = randi_range(min_chamber_height,max_chamber_height)
		for x in range(chamber_width):
			for y in range(chamber_height):
				erase_cell(Vector2i(chamber_x+x,chamber_y+y-8))
		 
		
func generate_points():
	var start_x = 5
	var start_y = ground_up[start_x] + cave_up[start_x]+ cave_height/2
	player_start_positrion = Vector2i(start_x,start_y)
	
	var boss_x = randi_range(60, world_width - 10)
	var boss_y = ground_up[boss_x] + cave_up[boss_x] + cave_height / 2
	boss_entrance_position = Vector2i(boss_x, boss_y)
	
	var boss_room_width = 30
	var boss_room_height = 20
	for x in range(boss_room_width):
		for y in range(boss_room_height):
			var cell = Vector2i(boss_x + x - boss_room_width / 2,boss_y + y - boss_room_height / 2)
			erase_cell(cell)
	var player = player_scene.instantiate()
	call_deferred("finish_player_spawn", player)

func finish_player_spawn(player):
	get_tree().current_scene.add_child(player)
	player.global_position = to_global(map_to_local(player_start_positrion))


func generate_branch():
	for i in range(number_of_branch):
		var branch_x = randi_range(0,world_width-branch_length)
		var branch_y = ground_up[branch_x] + cave_up[branch_x] + cave_height/2
		var start_y = branch_y
		var direction = [-1,1].pick_random()
		
		for x in range(branch_length):
			if randi_range(0,30)==0:
				direction*=-1
			var change = randi_range(min_branch_height,max_branch_height)
			branch_y+= change *direction
			branch_y = clamp(branch_y,start_y - min_branch_stop, start_y+max_branch_stop)
			if branch_y <= start_y - min_branch_stop:
				direction = 1
			elif  branch_y >= start_y + max_branch_stop:
				direction = -1
			for  y in range(branch_width):
				erase_cell(Vector2i(branch_x+x,branch_y - branch_width/2 + y))
			

