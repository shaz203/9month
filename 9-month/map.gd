extends Node2D

@export_group("Level Settings")
@export var level_width: int = 180
@export var level_height: int = 32
@export var ground_y: int = 24

@export_group("Tile Settings")
@export var tile_source_id: int = 0

@export var ground_tile: Vector2i = Vector2i(1, 0)
@export var platform_tile: Vector2i = Vector2i(3, 0)

@export_group("Room Settings")
@export var minimum_rooms: int = 4
@export var maximum_rooms: int = 8

@export var minimum_room_width: int = 12
@export var maximum_room_width: int = 20

@export var minimum_room_height: int = 8
@export var maximum_room_height: int = 12

@export_group("Platform Settings")
@export var platform_count: int = 20

@onready var terrain: TileMapLayer = $Node2D/TileMapLayer
@onready var player: CharacterBody2D = $player

var spawn_position: Vector2
var exit_position: Vector2

var generated_rooms: Array[Rect2i] = []

var rng := RandomNumberGenerator.new()

func generate_level() -> void:

	rng.randomize()

	terrain.clear()

	generated_rooms.clear()

	generate_ground()



	player.global_position = spawn_position
	
	

func generate_ground() -> void:
	var current_height := ground_y
	for x in range(level_width):
		# Occasionally change ground height.
		if rng.randf() < 0.15:
			current_height += rng.randi_range(-1, 1)
			
		current_height = clampi(
			current_height,
			ground_y - 3,
			ground_y + 3
		)
		# Fill terrain beneath the surface.
		for y in range(current_height, level_height):
			terrain.set_cell(
				Vector2i(x, y),
				tile_source_id,
				ground_tile
			)
			
