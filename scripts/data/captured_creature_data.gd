class_name CapturedCreatureData
extends Resource

## This class represents the data associated with a captured creature in the game.

## Mark enum for captured creatures, representing different symbols.
enum Mark {NONE, CROSS, SQUARE, TRIANGLE, CIRCLE}
## Dictionary mapping each Mark enum value to its corresponding texture resource.
const MARK_TEXTURES: Dictionary[Mark, Texture2D] = {
	Mark.CROSS: preload("res://sprites/creatures/marks/cross.png"),
	Mark.SQUARE: preload("res://sprites/creatures/marks/square.png"),
	Mark.TRIANGLE: preload("res://sprites/creatures/marks/triangle.png"),
	Mark.CIRCLE: preload("res://sprites/creatures/marks/circle.png"),
}

## Initializes a new instance of CapturedCreatureData with default values.
@export var instance_id: String = ""
@export var surname: String = ""
@export var species: CreatureData
@export var favorite: bool = false
@export var mark: Mark = Mark.NONE
@export var custom_tag: Array[String] = []

## Returns the texture associated with the creature's mark.
func get_mark_texture() -> Texture2D:
	return MARK_TEXTURES.get(mark)

## Converts the captured creature data into a dictionary for serialization.
func to_dict() -> Dictionary:
	var res: Dictionary
	res.set("instance_id", instance_id)
	res.set("surname", surname)
	res.set("species_id", species.id)
	res.set("favorite", favorite)
	res.set("mark", mark)
	res.set("custom_tag", custom_tag)

	return res

## Loads a captured creature data from a serialized dictionary entry
static func from_dict(data: Dictionary, species_data: CreatureData) -> CapturedCreatureData:
	var res : CapturedCreatureData = CapturedCreatureData.new()
	
	res.instance_id = data.get("instance_id", "")
	res.surname = data.get("surname", "")
	res.species = species_data
	res.favorite = data.get("favorite", false)
	res.mark = data.get("mark", Mark.NONE)
	res.custom_tag.assign(data.get("custom_tag", []))
	
	return res
