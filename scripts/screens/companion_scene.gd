extends Control

## Displays the active companion and walking counters.

## UI elements
@onready var companion_label: Label = $margin/column/companion_lbl
@onready var companion_image: TextureRect = $margin/column/companion
@onready var step_label: Label = $margin/column/step_lbl
@onready var watts_label: Label = $margin/column/watts_lbl
@onready var step_btn: Button = $margin/column/add_step_btn ## TEMPORARY
@onready var change_companion_btn: Button = $margin/column/change_companion_btn

var _active: CapturedCreatureData

func _ready() -> void:
	step_btn.pressed.connect(_add_step)
	_update_counters()
	if not GameState.active_team.is_empty():
		change_companion_btn.pressed.connect(_change_companion)
	else: change_companion_btn.modulate = Color(0,0,0,0)
	_show_companion()

## TEMPORARY: Add steps and watts when the button is pressed
func _add_step() -> void:
	GameState.steps += 20
	GameState.watts += 1
	GameState.save_game()
	_update_counters()

## TEMPORARY: Update the step and watts labels
func _update_counters() -> void:
	step_label.text = "Step : %d" % GameState.steps
	watts_label.text = "Watts : %d" % GameState.watts

## TEMPORARY: Change the companion to the next one in the CREATURES array
func _change_companion() -> void:
	GameState.companion_index = (GameState.companion_index + 1) % GameState.active_team.size()
	GameState.save_game()
	_show_companion()

## Show the currently selected companion's name, type, and portrait
func _show_companion() -> void:
	if GameState.active_team.is_empty() or GameState.active_team[GameState.companion_index] == "":
		_active = null
		companion_label.text = "No active companion"
		companion_image.texture = null
		return

	if GameState.companion_index >= GameState.active_team.size():
		GameState.companion_index = 0

	_active = GameState.captured_creatures[GameState.active_team[GameState.companion_index]]
	companion_label.text = "%s\n%s: %s Type" % [_active.surname,_active.species.display_name,_active.species.get_type_name(),]

	if _active.species.portrait != null:
		companion_image.texture = _active.species.portrait
	else:
		companion_image.texture = preload("res://icon.svg")
