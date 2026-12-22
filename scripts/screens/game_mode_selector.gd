extends Control

## This script manages the game mode selection screen, allowing the player to choose between different game modes.

## Signals
signal expedition_requested
signal box_requested
signal bag_requested
signal options_requested

## UI elements
@onready var exp_btn: Button = $margin/grid/exp_btn
@onready var box_btn: Button = $margin/grid/box_btn
@onready var bag_btn: Button = $margin/grid/bag_btn
@onready var opt_btn: Button = $margin/grid/opt_btn

## Connects button signals to their respective handlers.
func _ready() -> void:
	exp_btn.pressed.connect(_on_exp_pressed)
	box_btn.pressed.connect(_on_box_pressed)
	bag_btn.pressed.connect(_on_bag_pressed)
	opt_btn.pressed.connect(_on_opt_pressed)

## Emits the expedition_requested signal.
func _on_exp_pressed() -> void:
	expedition_requested.emit()

## Emits the box_requested signal.
func _on_box_pressed() -> void:
	box_requested.emit()

## Emits the bag_requested signal.
func _on_bag_pressed() -> void:
	bag_requested.emit()

## Emits the options_requested signal.
func _on_opt_pressed() -> void:
	options_requested.emit()
