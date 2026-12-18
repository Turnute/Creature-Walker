extends Control

## Displays the active companion and walking counters.

## TEMPORARY: Preload all creature data resources into an array for easy swapping between them
const CREATURES: Array[CreatureData] = [
	preload("res://data/creatures/pigasus.tres"),
	preload("res://data/creatures/lifebulb.tres"),
	preload("res://data/creatures/bitmin.tres"),
	preload("res://data/creatures/pigeon.tres"),
]

## Currently selected companion index in the CREATURES array
var companion_index := 0

## UI elements
@onready var companion_label: Label = $margin/column/companion_lbl
@onready var companion_image: TextureRect = $margin/column/companion
@onready var step_label: Label = $margin/column/step_lbl
@onready var watts_label: Label = $margin/column/watts_lbl
@onready var step_btn: Button = $margin/column/add_step_btn ## TEMPORARY

## Gameplay variables
var steps := 0
var watts := 0

func _ready() -> void:
	step_btn.pressed.connect(_add_step)
	_update_counters()
	$margin/column/change_companion_btn.pressed.connect(_change_companion)
	_show_companion()

## TEMPORARY: Add steps and watts when the button is pressed
func _add_step() -> void:
	steps += 20
	watts += 1
	_update_counters()

## TEMPORARY: Update the step and watts labels
func _update_counters() -> void:
	step_label.text = "Step : %d" % steps
	watts_label.text = "Watts : %d" % watts

## TEMPORARY: Change the companion to the next one in the CREATURES array
func _change_companion() -> void:
	companion_index = (companion_index + 1) % CREATURES.size()
	_show_companion()

## TEMPORARY: Show the currently selected companion's name, type, and portrait
func _show_companion() -> void:
	var creature: CreatureData = CREATURES[companion_index]
	companion_label.text = "%s\nType: %s" % [creature.display_name,creature.get_type_name(),]

	if creature.portrait != null:
		companion_image.texture = creature.portrait
	else:
		companion_image.texture = preload("res://icon.svg")
