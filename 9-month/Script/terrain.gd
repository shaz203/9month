extends TileMapLayer

@export var world_width = 500
@export var ground_height = 10
@export var world_height = 25

var dirt_tile = Vector2i(2, 0)
var stone_tile = Vector2i(3, 0)
var stone_tile1 = Vector2i(2,1)

var platform_tile = Vector2i(0, 0)
var min_platform_length = 4
var max_platform_length = 8
var numberplatform = 5
var min_plat_height = 6
var max_plat_height = 4
var checker= []
var ground_up = []


func _ready() -> void:
	generate_terrain()
	generate_platform()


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
			if  y < random_height+5:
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
		var height = randi_range(min_plat_height,max_plat_height) - ground_up[platform_start]
		for x in range(platfrom_length):
			if platform_start in checker:
				break
			checker.append(platform_start)
			set_cell(Vector2i(platform_start,height),0,platform_tile)
			platform_start = platform_start + 1
	
