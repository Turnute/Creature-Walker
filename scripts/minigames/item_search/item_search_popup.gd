class_name ItemSearchPopup
extends Control

## Emitted when the minigame is finished.
signal finished(found: bool)

## UI Elements
@onready var _chests: GridContainer = $center/panel/margin/content/chests
@onready var _message: RichTextLabel = $center/panel/margin/content/message
@onready var _close_button: Button = $center/panel/margin/content/close_btn

## Messages to display when a searched chest is empty
const EMPTY_MESSAGES : Array[String] = [
	"It's full of... nothing!",
	"Not even a coin...",
	"Just an awkward silence.",
	"My disappointment is immeasurable."
]
## Max number of tries
const MAX_TRIES : int = 3 

## Index of the chest containing the item
var _item_index: int = -1
## Whether the item has been found
var _item_found : bool = false
## Current number of tries
var _tries : int = 0
## Item the player gets on success
var _item: ItemData

## Initializes the popup and connects signals.
func _ready() -> void:
	_item_index = randi_range(0, _chests.get_child_count() - 1)
	
	for i in range(_chests.get_child_count()):
		var chest : Button = _chests.get_child(i) as Button
		chest.pressed.connect(_on_chest_pressed.bind(i))
	
	_message.text = "Choose a chest!"
	_close_button.text = "Continue"
	_close_button.disabled = true
	_close_button.pressed.connect(_on_close_pressed)

## Handles a chest being pressed.
func _on_chest_pressed(index : int) -> void:
	var chest: Chest = _chests.get_child(index) as Chest
	
	if _item_found or chest.opened or _tries == MAX_TRIES:
		return
	
	_tries += 1
	if _tries == MAX_TRIES:
		_message.text = "You lost!\nThe chests are running away..."
	
	var found: bool = index == _item_index
	if found:
		chest.open(_item)
	else: chest.open()
	
	if not found and _tries != MAX_TRIES:
		_message.text = EMPTY_MESSAGES.pick_random()
		_play_reactions(index)
		return
	if found:
		_item_found = true
		_message.text = "You found some [b]%s[/b] [img=32]%s[/img] !" % [_item.display_name, _item.icon.resource_path]
		GameState.add_item(_item.id)
	
	for child in _chests.get_children():
		var other: Chest = child as Chest
		other.react("")
		other.disabled = true

	_close_button.disabled = false
	_close_button.grab_focus()

## Handles the close button being pressed.
func _on_close_pressed() -> void:
	_close_button.disabled = true
	finished.emit(_item_found)

## Converts a chest index into (row, column).
func _chest_cell(index: int) -> Vector2i:
	@warning_ignore("integer_division")
	var row: int = index / _chests.columns
	return Vector2i(row, index % _chests.columns)

## Checks orthogonal adjacency.
func _are_chests_adjacent(a: int, b: int) -> bool:
	var delta: Vector2i = _chest_cell(a) - _chest_cell(b)
	return absi(delta.x) + absi(delta.y) == 1

## Updates every chest's reaction after an empty selection.
func _play_reactions(opened_index: int) -> void:
	var nearby: bool = _are_chests_adjacent(opened_index, _item_index)

	for i in range(_chests.get_child_count()):
		var chest: Chest = _chests.get_child(i) as Chest
		var reaction: String = ""

		if not nearby:
			reaction = "relieved"
		elif _are_chests_adjacent(opened_index, i):
			reaction = "stress"

		chest.react(reaction)
