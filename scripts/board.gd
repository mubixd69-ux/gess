extends Node2D

var square_size = 80
var board_size = 8
var tile_scene = preload("res://scenes/tile.tscn")
var tiles = []
var board_state = []
var piece_nodes = []
var selected_square = Vector2i(-1, -1)
var current_turn = "w"

var light_color = Color(0.93, 0.93, 0.85)
var dark_color = Color(0.45, 0.35, 0.25)
var select_color = Color(0.95, 0.85, 0.35)

var back_row = ["rook", "knight", "bishop", "queen", "king", "bishop", "knight", "rook"]
var piece_letters = {
	"pawn": "P", "rook": "R", "knight": "N",
	"bishop": "B", "queen": "Q", "king": "K"
}

func _ready() -> void:
	var window_size = get_viewport_rect().size
	var board_pixel_size = square_size * board_size
	
	position = Vector2(
		(window_size.x - board_pixel_size) / 2,
		(window_size.y - board_pixel_size) / 2
	)
	
	create_board()
	setup_pieces()
	draw_pieces()

func create_board():
	
	for y in range(board_size):
		var row = []
		for x in range(board_size):
			var new_tile = tile_scene.instantiate()
			add_child(new_tile)
			new_tile.position = Vector2(x * square_size, y * square_size)
			
			new_tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
			
			row.append(new_tile)
		tiles.append(row)
	
	reset_tile_colors()
	
func reset_tile_colors():
	for y in range(board_size):
		for x in range(board_size):
			if (x + y) % 2 == 0:
				tiles[y][x].color = light_color
			else:
				tiles[y][x].color = dark_color

func setup_pieces():
	board_state.clear()
	for y in range(board_size):
		var row = []
		for x in range(board_size):
			row.append("")
		board_state.append(row)
	
	for x in range(board_size):
		board_state[0][x] = "b_" + back_row[x]
		board_state[1][x] = "b_pawn"
		board_state[6][x] = "w_pawn"
		board_state[7][x] = "w_" + back_row[x]

func draw_pieces():
	for node in piece_nodes:
		node.queue_free()
	piece_nodes.clear()
	
	for y in range(board_size):
		for x in range(board_size):
			var piece = board_state[y][x]
			if piece == "":
				continue
			
			var label = Label.new()
			label.text = piece_letters[piece.split("_")[1]]
			label.size = Vector2(square_size, square_size)
			label.position = Vector2(x * square_size, y * square_size)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 46)
			
			if piece.begins_with("w"):
				label.add_theme_color_override("font_color", Color(1, 1, 1))
			else:
				label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
			
			add_child(label)
			piece_nodes.append(label)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local_pos = get_local_mouse_position()
		var gx = int(local_pos.x / square_size)
		var gy = int(local_pos.y / square_size)
		
		if gx < 0 or gx >= board_size or gy < 0 or gy >= board_size:
			return
		handle_click(gx, gy)

func handle_click(x, y):
	var clicked = Vector2i(x, y)
	
	if selected_square == Vector2i(-1, -1):
		if board_state[y][x] != "":
			selected_square = clicked
			tiles[y][x].color = select_color
	else:
		if clicked == selected_square:
			selected_square = Vector2i(-1, -1)
			reset_tile_colors()
		else:
			if is_valid_move(selected_square, clicked):
				move_piece(selected_square, clicked)
			selected_square = Vector2i(-1, -1)
			reset_tile_colors()

func move_piece(from_square, to_square):
	var piece = board_state[from_square.y][from_square.x]
	board_state[to_square.y][to_square.x] = piece
	board_state[from_square.y][from_square.x] = ""
	
	draw_pieces()
	
	if current_turn == "w":
		current_turn = "b"
	else:
		current_turn = "w"
	
	get_window().title = "turn: " + current_turn
		
	
func is_path_clear(from_square, to_square):
	var step_x = signi(to_square.x - from_square.x)
	var step_y = signi(to_square.y - from_square.y)
	
	var x = from_square.x + step_x
	var y = from_square.y + step_y
	
	while x != to_square.x or y != to_square.y:
		if board_state[y][x] != "":
			return false
		x += step_x
		y += step_y
	return true
	

func is_valid_move(from_square, to_square):
	var piece = board_state[from_square.y][from_square.x]
	var target = board_state[to_square.y][to_square.x]
	
	if piece == "":
		return false
	
	var color = piece.split("_")[0]
	var type = piece.split("_")[1]
	
	if color != current_turn:
		return false
	
	if target != "" and target.split("_")[0] == color:
		return false
	
	var dx = to_square.x - from_square.x
	var dy = to_square.y - from_square.y
	
	var dir = -1 if color == "w" else 1
	
	if type == "pawn":
		if dx == 0 and dy == dir and target == "":
			return true
		
		var start_row = 6 if color == "w" else 1
		if dx == 0 and dy == dir * 2 and target == "" and from_square.y == start_row:
			if board_state[from_square.y + dir][from_square.x] == "":
				return true
		
		if abs(dx) == 1 and dy == dir and target != "":
			return true
		
		return false
	
	if type == "knight":
		if (abs(dx) == 1 and abs(dy) == 2) or (abs(dx) == 2 and abs(dy) == 1):
			return true
		return false
	
	if type == "king":
		if abs(dx) <= 1 and abs(dy) <= 1:
			return true
		return false
	
	if type == "rook":
		if dx != 0 and dy != 0:
			return false
		return is_path_clear(from_square, to_square)
	
	if type == "bishop":
		if abs(dx) != abs(dy):
			return false
		return is_path_clear(from_square, to_square)
	
	if type == "queen":
		if dx != 0 and dy != 0 and abs(dx) != abs(dy):
			return false
		return is_path_clear(from_square, to_square)
	
	return false
	
		
	
	
	
	
	
