extends Control

## Handles the player's creature collection and team selection

## Signals
signal back_requested

## Constants
const SLOT_SCENE: PackedScene = preload("res://scenes/components/CreatureSlot.tscn")

## Exported variables
@export var _storage: Array[CapturedCreatureData] = []
@export var _team: Array[CapturedCreatureData] = []

## UI elements
@onready var _grid: GridContainer = $margin/column/box_area/creatures_grid
@onready var _team_container: HBoxContainer = $margin/column/team_row/team_slots
@onready var _validate_btn: Button = $margin/column/validate_btn


## Functions
## Initializes the screen by filling the storage and team containers with creature slots.
func _ready() -> void:
	_storage.assign(GameState.captured_creatures.values())

	_team.clear()
	for instance_id in GameState.active_team:
		_team.append(GameState.captured_creatures.get(instance_id, null))

	_fill_container(_grid, _storage, 16)
	_fill_container(_team_container, _team, 3)

	_validate_btn.pressed.connect(_on_validate_pressed)

## Fills a given container with creature slots based on the provided array of captured creatures and the specified size.
func _fill_container(container: Container, array: Array[CapturedCreatureData], slot_count: int)->void:
	for i in range(slot_count):
		var slot: CreatureSlot = SLOT_SCENE.instantiate() as CreatureSlot
		if i < array.size():
			var data = array[i]
			slot._data = data
		container.add_child(slot)

## Handles the validation of the current team and storage, saving the game state and emitting a back request signal.
func _on_validate_pressed()-> void:
	GameState.active_team.clear()
	
	for creature in _storage:
		GameState.register_creature(creature)
	for i in range(_team.size()):
		if _team[i] != null:
			GameState.register_creature(_team[i])
			GameState.active_team.append(_team[i].instance_id)
		else:
			GameState.active_team.append("")
	
	GameState.save_game()
	back_requested.emit()
