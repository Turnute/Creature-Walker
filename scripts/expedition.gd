extends Control

## This script manages the expedition grid where the player can move around.

## Signals
signal expedition_finished

## Minimum grid size to ensure the game is playable.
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
## Exit position in the grid
var _exit_position : Vector2i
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
		_exit_position = _data.exit
		
		# Safety checks
		if _grid_size.x < MIN_GRID_SIZE.x or _grid_size.y < MIN_GRID_SIZE.y:
			push_error("ERROR: grid size is " + str(_grid_size) + ", should be more than " + str(MIN_GRID_SIZE))
			_grid_size = MIN_GRID_SIZE
		if _is_oob(_player_position):
			push_error("ERROR: player starting position is out of bounds: " + str(_player_position))
			_player_position = Vector2i(0,0)
		if _is_oob(_exit_position):
			push_error("ERROR: exit position is out of bounds: " + str(_exit_position))
			_exit_position = _grid_size - Vector2i.ONE

## Returns true if the given position is out-of-bounds
func _is_oob(pos : Vector2i) -> bool :
	return pos.x >= _grid_size.x or pos.x < 0 or  pos.y >= _grid_size.y or pos.y < 0

## Handles the event when a cell button is pressed. Updates the player's position if the cell is adjacent and refreshes the grid.
func _on_cell_pressed(btn: Button) -> void:
	var index : int = _buttons.find(btn)
	var cell = _index_to_cell(index)
	
	if _is_adjacent_to_player(cell):
		_player_position = cell
		_on_cell_entered(cell)
		_refresh_grid()

	print("Location: ", cell.x, ", ", cell.y)
	return

func _on_cell_entered(cell : Vector2i) -> void :
	if cell == _exit_position:
		print("EXIT REACHED! YOU WIN!")
		expedition_finished.emit()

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
		# Special tiles indicators
		if i == _cell_to_index(_player_position):
			_buttons[i].text += "\n@"
		if i == _cell_to_index(_exit_position):
			_buttons[i].text += "\n[EXIT]"
		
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

## Converts a cell position (x, y) to an index (x * _grid_size.y + y)
func _cell_to_index(pos : Vector2i) -> int :
	return pos.x * _grid_size.y + pos.y
