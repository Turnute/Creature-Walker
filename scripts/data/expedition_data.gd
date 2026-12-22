class_name ExpeditionData
extends Resource

## This class represents the data for an expedition level. It is a Resource that can be saved as a .tres file and loaded into the game.

## ID: Unique identifier for the level
@export var id: String
## Display name: Name of the level to be displayed in the UI
@export var display_name: String
## Description of the level
@export_multiline var description: String
## Non-negative encounter weights, normalized into probabilities
@export var bestiary: Dictionary[CreatureData, float]
## Non-negative item weights, normalized into probabilities
@export var items: Dictionary[ItemData, float]
## Grid dimensions: x = rows, y = columns
@export var grid_size: Vector2i
## Walls separating adjacent grid cells.
@export var walls: Array[WallData] = []
## Location of creature encounter tiles
@export var creature_tiles: Array[Vector2i]
## Location of item encounter tiles
@export var item_tiles: Array[Vector2i]
## Location of keys (exit will be left unlocked if empty)
@export var keys: Array[Vector2i]
## Location of player starting position
@export var player_start: Vector2i
## Location of exit
@export var exit: Vector2i
## Background texture for the banner
@export var banner_texture: Texture2D
## Background texture for the level
@export var level_texture: Texture2D

## Returns a normalized spawn rate of a given creature within the level
func get_spawn_rate(creature: CreatureData) -> float:
	if not bestiary.has(creature) and bestiary.get(creature) != 0.0:
		return 0.0
	
	var total : float = 0.0
	for rate in bestiary.values():
		total += rate
	
	if total <= 0.0:
		return 0.0

	return bestiary.get(creature) / total

## Returns a dictionary with normalized weights.
func get_normalized_rates(dictionary: Dictionary) -> Dictionary:
	var total: float = 0.0

	for rate in dictionary.values():
		total += rate

	var res: Dictionary = dictionary.duplicate()

	for item in res.keys():
		if total > 0.0:
			res[item] = dictionary[item] / total
		else:
			res[item] = 0.0

	return res
