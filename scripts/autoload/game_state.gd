extends Node

const SAVE_PATH: String = "user://save.json"

## Player's persistent walking counters.
var steps: int = 0
var watts: int = 0

## Index of the selected companion.
var companion_index: int = 0

## Debug Mode
var debug : bool = false

func _ready() -> void:
	_load_game()

## Restores player data from disk, keeping defaults if no save exists.
func _load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Could not open the save file for reading.")
		return false

	var content: String = file.get_as_text()
	file.close()

	var data: Variant = JSON.parse_string(content)

	if not data is Dictionary:
		push_error("Invalid save file.")
		return false

	steps = int(data.get("steps", 0))
	watts = int(data.get("watts", 0))
	companion_index = int(data.get("companion_index", 0))

	return true

## Writes the current player data to disk.
func save_game() -> bool:
	var data: Dictionary = {
		"steps": steps,
		"watts": watts,
		"companion_index": companion_index
	}
	
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	if file == null:
		push_error("Could not open the save file for writing.")
		return false
	
	var success: bool = file.store_string(JSON.stringify(data, "\t"))
	file.close()
	
	if not success:
		push_error("Could not write the save data.")
	
	return success

## Resets player data and saves the default values.
func wipe_data() -> bool:
	steps = 0
	watts = 0
	companion_index = 0
	
	return save_game()
