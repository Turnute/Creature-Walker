extends Control

## This script manages the game mode selection screen, allowing the player to choose between different game modes.

## Signals
signal expedition_requested

## UI elements
@onready var exp_btn: Button = $margin/grid/exp_btn

## Called when the node enters the scene tree for the first time. Connects button signals to their respective handlers.
func _ready() -> void:
	exp_btn.pressed.connect(_on_exp_pressed)

## Handles the event when the expedition button is pressed. Emits the expedition_requested signal to notify other parts of the game that the player has requested to start an expedition.
func _on_exp_pressed() -> void:
	expedition_requested.emit()
