class_name ItemSearchPopup
extends Control

## Emitted when the minigame is finished.
signal finished(found: bool)

## UI Elements
@onready var _chests: GridContainer = $center/panel/margin/content/chests
@onready var _message: Label = $center/panel/margin/content/message
@onready var _close_button: Button = $center/panel/margin/content/close_btn

func _ready() -> void:
	for i in range(_chests.get_child_count()):
		var chest : Button = _chests.get_child(i) as Button
		chest.pressed.connect(_on_chest_pressed.bind(i))
	
	_close_button.pressed.connect(_on_close_pressed)
	_close_button.grab_focus()

func _on_chest_pressed(index : int) -> void:
	_message.text = "Chest %d selected." % (index +1)

func _on_close_pressed() -> void:
	_close_button.disabled = true
	finished.emit(false)
