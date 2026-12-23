extends Control

## Handles the player's creature collection and team selection

signal back_requested

const SLOT_SCENE: PackedScene = preload("res://scenes/components/CreatureSlot.tscn")

@export var _storage: Array[CapturedCreatureData] = []
@export var _team: Array[CapturedCreatureData] = []

@onready var _grid: GridContainer = $margin/column/box_area/creatures_grid
@onready var _team_container: HBoxContainer = $margin/column/team_row/team_slots
@onready var _validate_btn: Button = $margin/column/validate_btn

func _ready() -> void:
	_fill_container(_grid, _storage, 16)
	_fill_container(_team_container, _team, 3)
	
	_validate_btn.pressed.connect(_on_validate_pressed)

func _fill_container(container: Container, array: Array[CapturedCreatureData], size: int)->void:
	for i in range(size):
		var slot: CreatureSlot = SLOT_SCENE.instantiate() as CreatureSlot
		if i < array.size():
			var data = array[i]
			slot._data = data
		container.add_child(slot)

func _on_validate_pressed()-> void:
	GameState.save_game()
	back_requested.emit()
