extends Control

@onready var _grid : GridContainer = $MarginContainer/GridContainer
@export var _grid_size : Vector2i = Vector2i(6,4) # ROW, COLUMN
var _buttons : Array[Button]
var _player_position: Vector2i = Vector2i.ZERO
var _explored_cells: Array[Vector2i] = []

func _ready() -> void:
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
	var row: int = index / _grid_size.y
	var column: int = index % _grid_size.y
	
	return Vector2i(row, column)

## Formats coordinates starting at 1 for display.
func _cell_to_text(cell : Vector2i) -> String:
	return "" + str(cell.x+1) + ", " + str(cell.y+1)

func _is_adjacent_to_player(cell : Vector2i) -> bool:
	var row_distance = abs(_player_position.x - cell.x)
	var col_distance = abs(_player_position.y - cell.y)
	
	return row_distance + col_distance == 1

func _refresh_grid() -> void:
	for i in range(_buttons.size()):
		var cell : Vector2i = _index_to_cell(i)
		
		# Text
		_buttons[i].text = _cell_to_text(cell)
		if i == _player_position.x * _grid_size.y + _player_position.y:
			_buttons[i].text += "\n@"
			
		# Exploration
		var is_visible: bool = cell == _player_position or _is_adjacent_to_player(cell)

		if is_visible and not _explored_cells.has(cell):
			_explored_cells.append(cell)

		# Appearance
		if is_visible:
			_buttons[i].modulate = Color.WHITE
		elif _explored_cells.has(cell):
			_buttons[i].modulate = Color.GRAY
		else:
			_buttons[i].text = "?"
			_buttons[i].modulate = Color.WHITE
