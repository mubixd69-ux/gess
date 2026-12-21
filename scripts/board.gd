extends Node2D

var square_size = 80
var board_size = 8
var tile_scene = preload("res://scenes/tile.tscn")

func _ready() -> void:
	var window_size = get_viewport_rect().size
	var board_pixel_size = square_size * board_size
	
	position = Vector2(
		(window_size.x - board_pixel_size) / 2,
		(window_size.y - board_pixel_size) / 2
	)
	
	create_board()

func create_board():
	for x in range(board_size):
		for y in range(board_size):
			
			var new_tile = tile_scene.instantiate()
			
			add_child(new_tile)
			
			new_tile.position = Vector2(x * square_size, y * square_size)
			
			if (x + y) % 2 == 0:
				new_tile.color = Color(0.93, 0.93, 0.85)
			else:
				new_tile.color = Color(0.45, 0.35, 0.25)
	
	
	
	
	
	
