extends Node

## Constants
const SAVE_PATH: String = "user://save.json"
const SPECIES_BY_ID: Dictionary[String, CreatureData] = {
	"pigasus": preload("res://data/creatures/pigasus.tres"),
	"bitmin": preload("res://data/creatures/bitmin.tres"),
	"lifebulb": preload("res://data/creatures/lifebulb.tres"),
	"pigeon": preload("res://data/creatures/pigeon.tres"),
}

## Player's persistent walking counters.
var steps: int = 0
var watts: int = 0

## Index of the selected companion.
var companion_index: int = 0

## Player inventory
var inventory: Dictionary[String, int] = {}

## Captured creatures storage
var captured_creatures: Dictionary[String, CapturedCreatureData] = {}
## Active player team
var active_team: Array[String]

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
	# TODO inventory = data.get("inventory", {})
	
	captured_creatures.clear()
	active_team.clear()
	
	var serialized_creatures: Dictionary = Dictionary(data.get("serialized_creatures", {}))
	for creature_data in serialized_creatures.values():
		var species_id: String = creature_data.get("species_id", "")
		var species_data: CreatureData = SPECIES_BY_ID.get(species_id)
		if species_data == null:
			push_error("Could not load a creature of missing species id: " + species_id)
			continue
		var creature := CapturedCreatureData.from_dict(creature_data, species_data)
		register_creature(creature)
	
	var serialized_team: Array = data.get("serialized_team", [])
	for instance_id in serialized_team:
		var creature_id: String = str(instance_id)
		active_team.append(creature_id if captured_creatures.has(creature_id) else "")
		
	return true

## Writes the current player data to disk.
func save_game() -> bool:
	var data: Dictionary = {
		"steps": steps,
		"watts": watts,
		"companion_index": companion_index,
		"inventory": inventory
	}
	var serialized_creatures: Dictionary
	var serialized_team: Array[String]
	for key in captured_creatures.keys():
		serialized_creatures.set(key, captured_creatures[key].to_dict())
	for c_id in active_team:
		serialized_team.append(c_id)
	data.set("serialized_creatures", serialized_creatures)
	data.set("serialized_team", serialized_team)
	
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
	captured_creatures.clear()
	active_team.clear()
	
	return save_game()

## Registers a new captured creature in the player's collection.
func register_creature(creature: CapturedCreatureData) -> void:
	if creature != null and creature.instance_id != "":
		captured_creatures.set(creature.instance_id, creature)

## Registers a new item using its ID in the player's inventory
func add_item(item: String) -> void:
	if inventory.has(item):
		inventory[item] += 1
	inventory.set(item, 1)

## Removes an item using its ID from the player's inventory
func remove_item(item: String) -> void:
	if inventory.has(item) and inventory[item] > 0:
		inventory[item] -= 1
	push_error("Failed to remove %s item from inventory!", item)

## Returns the quantity of a specific item in the player's inventory
func get_item_quantity(item: String) -> int:
	if inventory.has(item):
		return inventory[item]
	return 0
