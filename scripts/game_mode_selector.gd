extends Control

## This script manages the game mode selection screen, allowing the player to choose between different game modes.

## Signals
signal expedition_requested

## UI elements
@onready var exp_btn: Button = $margin/grid/exp_btn

## Connects button signals to their respective handlers.
func _ready() -> void:
	exp_btn.pressed.connect(_on_exp_pressed)

## Emits the expedition_requested signal to notify that the player has requested to start an expedition.
func _on_exp_pressed() -> void:
	expedition_requested.emit()
