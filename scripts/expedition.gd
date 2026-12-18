extends Control

## This script manages the expedition grid where the player can move around.

const MIN_GRID_SIZE : Vector2i = Vector2i(4, 4)

## Grid container for the expedition cells
@onready var _grid : GridContainer = $margin/grid
## Corresponding expedition_data resource (default board will be generated if left empty)
@export var _data : ExpeditionData = null
## Grid size in terms of rows and columns. The grid will be created dynamically based on this size.
var _grid_size : Vector2i = Vector2i(4, 4) # ROW, COLUMN
## Array to hold the buttons representing each cell in the grid
var _buttons : Array[Button]
## Player's current position in the grid
var _player_position: Vector2i
## Cells revealed at least once, including adjacent cells.
var _explored_cells: Array[Vector2i] = []

## Sets up the grid and connects button signals.
func _ready() -> void:
	_load_data(_data)
	
	# SETTING UP THE GRID
	_grid.columns = _grid_size.y

	for i in range(_grid_size.x):
		for j in range(_grid_size.y):
			var btn : Button = Button.new()
			btn.pressed.connect(_on_cell_pressed.bind(btn))
			btn.custom_minimum_size = Vector2(56, 56)
			_buttons.append(btn)
			_grid.add_child(btn)
	
	_refresh_grid()

## Loads level settings and corrects invalid dimensions.
func _load_data(data : ExpeditionData) -> void :
	if data != null:
		_grid_size = data.grid_size
		_player_position = data.player_start
		
		# Safety checks
		if _grid_size.x < MIN_GRID_SIZE.x or _grid_size.y < MIN_GRID_SIZE.y:
			push_error("ERROR: grid size is " + str(_grid_size) + ", should be more than " + str(MIN_GRID_SIZE))
			_grid_size = MIN_GRID_SIZE
		if _player_position.x >= _grid_size.x or _player_position.x < 0 or  _player_position.y >= _grid_size.y or _player_position.y < 0:
			push_error("ERROR: player starting position is out of bounds: " + str(_player_position))
			_player_position = Vector2i(0,0)

## Handles the event when a cell button is pressed. Updates the player's position if the cell is adjacent and refreshes the grid.
func _on_cell_pressed(btn: Button) -> void:
	var index : int = _buttons.find(btn)
	var cell = _index_to_cell(index)
	
	if _is_adjacent_to_player(cell):
		_player_position = cell
		_refresh_grid()

	print("Location: ", cell.x, ", ", cell.y)
	return

## Converts a flat index to (row, column).
func _index_to_cell(index : int) -> Vector2i:
	@warning_ignore("integer_division")
	var row: int = index / _grid_size.y
	var column: int = index % _grid_size.y
	
	return Vector2i(row, column)

## Formats coordinates starting at 1 for display.
func _cell_to_text(cell : Vector2i) -> String:
	return "" + str(cell.x+1) + ", " + str(cell.y+1)

## Checks if the given cell is adjacent to the player's current position. Returns true if the cell is directly next to the player (up, down, left, or right).
func _is_adjacent_to_player(cell : Vector2i) -> bool:
	var row_distance = abs(_player_position.x - cell.x)
	var col_distance = abs(_player_position.y - cell.y)
	
	return row_distance + col_distance == 1

## Refreshes the grid's appearance based on the player's position and explored cells.
## Updates button text and color to indicate visibility and exploration status.
func _refresh_grid() -> void:
	for i in range(_buttons.size()):
		var cell : Vector2i = _index_to_cell(i)
		
		# Text
		_buttons[i].text = _cell_to_text(cell)
		if i == _player_position.x * _grid_size.y + _player_position.y:
			_buttons[i].text += "\n@"
			
		# Exploration
		var is_cell_visible: bool = cell == _player_position or _is_adjacent_to_player(cell)

		if is_cell_visible and not _explored_cells.has(cell):
			_explored_cells.append(cell)

		# Appearance
		if is_cell_visible:
			_buttons[i].modulate = Color.WHITE
		elif _explored_cells.has(cell):
			_buttons[i].modulate = Color.GRAY
		else:
			_buttons[i].text = "?"
			_buttons[i].modulate = Color.WHITE
