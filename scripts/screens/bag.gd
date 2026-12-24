extends Control

## Displays the player's inventory.

## Preloaded PackedScene for an item row
const ITEM_ROW: PackedScene = preload("res://scenes/components/ItemRow.tscn")

@export var items: Array[ItemData] = []
@onready var _list: VBoxContainer = $margin/column/scroll/items
@onready var _scroll: ScrollContainer = $margin/column/scroll

## Initializes the expedition selection screen.
func _ready() -> void:
	# Hide the scroll bar
	_scroll.get_v_scroll_bar().modulate = Color(0,0,0,0)
	# Connect back_btn to its signal
	# Load expeditions
	for item: ItemData in items:
		if item == null:
			continue
	
		var row: ItemRow = ITEM_ROW.instantiate() as ItemRow
		_list.add_child(row)
		row.setup(item, 1, false)
