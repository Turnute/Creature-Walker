extends Control

## Manages the expedition grid, player movement and exploration.

## Emitted when the player reaches the unlocked exit.
signal expedition_finished
## Emitted when the player steps into an item tile
signal entered_item_tile

## Minimum grid size to ensure the game is playable.
const MIN_GRID_SIZE : Vector2i = Vector2i(4, 4)

## Grid container for the expedition cells
@onready var _grid : GridContainer = $margin/grid
## Collected keys label
@onready var _keys_label : Label = $keys_lbl
## Expedition configuration resource. Uses default values if not assigned.
@export var _data : ExpeditionData = null
## Scene displayed when an item tile is entered.
@export var item_search_scene: PackedScene
## Currently opened item-search popup.
var _item_popup: ItemSearchPopup = null
## Grid dimensions (rows, columns).
var _grid_size : Vector2i = Vector2i(4, 4) # ROW, COLUMN
## Array to hold the buttons representing each cell in the grid
var _buttons : Array[Button]
## Player's current position in the grid
var _player_position: Vector2i = Vector2i.ZERO
## Exit position in the grid
var _exit_position : Vector2i = _grid_size - Vector2i.ONE
## Cells revealed at least once, including adjacent cells.
var _explored_cells: Array[Vector2i] = []
## Maps key positions to their collection status.
var _keys: Dictionary[Vector2i, bool]
## Walls separating adjacent grid cells.
var _walls: Array[WallData]
## Maps item tiles positions to their collection status.
var _item_tiles: Dictionary[Vector2i, bool]
## Whether the player can see through walls
var _xray_vision: bool = false

var _bestiary: Dictionary[CreatureData, float]
var _items: Dictionary[ItemData, float]

## Initializes the expedition data and creates the grid buttons.
func _ready() -> void:
	_load_data(_data)
	entered_item_tile.connect(_open_item_popup)
	
	# SETTING UP THE GRID
	_grid.draw.connect(_draw_walls)
	_grid.sort_children.connect(_grid.queue_redraw)
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	
	_grid.columns = _grid_size.y

	for i in range(_grid_size.x):
		for j in range(_grid_size.y):
			var btn : Button = Button.new()
			btn.pressed.connect(_on_cell_pressed.bind(btn))
			btn.custom_minimum_size = Vector2(56, 56)
			_buttons.append(btn)
			_grid.add_child(btn)
	
	_refresh_grid()

## Loads expedition settings and corrects invalid grid dimensions
## and starting positions.
func _load_data(data : ExpeditionData) -> void :
	if data != null:
		_data = data
		_grid_size = data.grid_size
		_player_position = data.player_start
		_exit_position = data.exit
		_walls = data.walls
		
		_bestiary.assign(data.get_normalized_rates(data.bestiary))
		_items.assign(data.get_normalized_rates(data.items))
		
		print(str(_bestiary))
		print(str(_items))
		
		_register_mapping(data.keys, _keys, "Keys")
		_register_mapping(data.item_tiles, _item_tiles, "Item Tiles")
		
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

## Returns whether the given position is outside the grid.
func _is_oob(pos : Vector2i) -> bool :
	return pos.x >= _grid_size.x or pos.x < 0 or  pos.y >= _grid_size.y or pos.y < 0

## Maps in-bounds coordinates from source to target with an initial value of false. OOB coords are discarded.
func _register_mapping(source : Array[Vector2i], target: Dictionary[Vector2i, bool], collection_name: String) -> void:
	if source.is_empty():
		return
	
	for obj in source:
		if not _is_oob(obj):
			target.set(obj, false)
		else:
			push_error(
				"[%s] Item discarded during mapping: %s is out of bounds for grid of size %s."
				% [collection_name, obj, _grid_size]
			)

## Handles cell selection and moves the player if allowed.
func _on_cell_pressed(btn: Button) -> void:
	var index : int = _buttons.find(btn)
	var cell = _index_to_cell(index)
	
	# Entering the selected cell
	if _can_enter(cell):
		_player_position = cell
		_on_cell_entered(cell)
		_refresh_grid()
	else:
		print("Can't go there!")

	print("Location: ", cell.x, ", ", cell.y)
	return

## Handles cell interactions.
func _on_cell_entered(cell : Vector2i) -> void :
	if _keys.has(cell) and not _keys[cell]:
		_keys[cell] = true
	
	if _item_tiles.has(cell) and not _item_tiles[cell]:
		_item_tiles[cell] = true
		entered_item_tile.emit()
		return
	
	if cell == _exit_position and _is_exit_unlocked():
		print("EXIT REACHED! YOU WIN!")
		expedition_finished.emit()

## Returns whether the player is allowed to enter the given cell.
func _can_enter(cell : Vector2i) -> bool :
	if _item_popup != null:
		return false
	
	if not _is_adjacent_to_player(cell):
		return false

	if _has_wall(_player_position, cell):
		return false

	if cell == _exit_position:
		return _is_exit_unlocked()
	
	return true

## Converts a flat index to (row, column).
func _index_to_cell(index : int) -> Vector2i:
	@warning_ignore("integer_division")
	var row: int = index / _grid_size.y
	var column: int = index % _grid_size.y
	
	return Vector2i(row, column)

## Converts a cell position (x, y) to an index (x * _grid_size.y + y)
func _cell_to_index(pos : Vector2i) -> int :
	return pos.x * _grid_size.y + pos.y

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
		if GameState.debug :
			_buttons[i].text = _cell_to_text(cell)
		else : _buttons[i].text = ""
		# Special tiles indicators
		if i == _cell_to_index(_player_position):
			_buttons[i].text += "\n@"
		if i == _cell_to_index(_exit_position):
			if _is_exit_unlocked():
				_buttons[i].text += "\n[🔓]"
			else: _buttons[i].text += "\n[🔒]"
		if _keys.has(cell) and not _keys[cell]:
			_buttons[i].text += "\n🔑"
		if _item_tiles.has(cell) and not _item_tiles[cell]:
			_buttons[i].text += "\n🪎"
		
		# Exploration
		var is_cell_visible: bool = cell == _player_position or _is_adjacent_to_player(cell)
		if not _xray_vision:
			is_cell_visible = is_cell_visible and not _has_wall(_player_position, cell)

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
	
	_update_key_counter()
	_grid.queue_redraw()

## Updates the number of collected keys in the UI
func _update_key_counter() -> void:
	var collected: int = _keys.values().count(true)
	_keys_label.text = "🔑 : %d/%d" % [collected, _keys.size()]

## Returns whether all required keys have been collected.
## Returns true if no keys are required.
func _is_exit_unlocked() -> bool:
	for k in _keys:
		if not _keys[k]:
			return false

	return true

## Checks whether a wall exists in between two cells, in any order
func _has_wall(c1, c2 : Vector2i) -> bool:
	for w in _walls:
		if w != null and w.has(c1, c2):
			return true
	return false

## Draws discovered walls in the grid's local coordinates.
func _draw_walls() -> void:
	var half_h_gap: float = _grid.get_theme_constant("h_separation") / 2.0
	var half_v_gap: float = _grid.get_theme_constant("v_separation") / 2.0
	
	for w in _walls:
		if w == null:
			continue
		
		var a : Vector2i = w.cell_a
		var b : Vector2i = w.cell_b
		
		if _is_oob(a) or _is_oob(b):
			continue
		if abs(a.x - b.x) + abs(a.y - b.y) != 1:
			continue
		if not _explored_cells.has(a) and not _explored_cells.has(b):
			continue
		
		var rect_a: Rect2 = _buttons[_cell_to_index(a)].get_rect()
		var rect_b: Rect2 = _buttons[_cell_to_index(b)].get_rect()
		var start: Vector2
		var end: Vector2

		if a.x == b.x:
			# Same row: vertical wall between the buttons.
			var x: float = (
				minf(rect_a.end.x, rect_b.end.x)
				+ maxf(rect_a.position.x, rect_b.position.x)
			) / 2.0
			start = Vector2(x, rect_a.position.y - half_v_gap)
			end = Vector2(x, rect_a.end.y + half_v_gap)
		else:
			# Same column: horizontal wall between the buttons.
			var y: float = (
				minf(rect_a.end.y, rect_b.end.y)
				+ maxf(rect_a.position.y, rect_b.position.y)
			) / 2.0
			start = Vector2(rect_a.position.x - half_h_gap, y)
			end = Vector2(rect_a.end.x + half_h_gap, y)

		var nearby: bool = (
			a == _player_position or b == _player_position
			or _is_adjacent_to_player(a) or _is_adjacent_to_player(b)
		)
		var color: Color = Color.WHITE if nearby else Color.GRAY

		_grid.draw_line(start, end, color, 2.0)

## Opens the minigame over the current expedition.
func _open_item_popup() -> void:
	if _item_popup != null:
		return

	if item_search_scene == null:
		push_error("No item-search scene assigned.")
		return

	_item_popup = item_search_scene.instantiate() as ItemSearchPopup
	_item_popup.finished.connect(
		_on_item_popup_finished.bind(_player_position)
	)
	
	var item: ItemData = _draw_random_item()
	_item_popup._item = item
	
	add_child(_item_popup)

## Resolves the tile and resumes the expedition.
func _on_item_popup_finished(found: bool, cell: Vector2i) -> void:
	_item_popup.queue_free()
	_item_popup = null

	_refresh_grid()
	
	if found:
		var item: ItemData = _draw_random_item()
		print("Item found: ", item.display_name)

	# Resume other interactions on this cell.
	_on_cell_entered(cell)

## Random item selection
func _draw_random_item() -> ItemData:
	var roll: float = randf()
	var cmpt: float = 0.0
	var last: ItemData = null
	
	for item: ItemData in _items:
		if _items[item] <= 0.0:
			continue
		cmpt =+ _items[item]
		last = item
		if roll <= cmpt:
			return item

	return last
