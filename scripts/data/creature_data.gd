class_name CreatureData
extends Resource

## This class represents the data for a creature in the game. It is a Resource that can be saved as a .tres file and loaded into the game.
## The creature has an ID, a display name, a type (Magic, Science, Esotericism, or Common), and a portrait image.

## Creature types
enum Type { MAGIC, SCIENCE, ESOTERICISM, COMMON }

## Corresponding type names for display purposes
const TYPE_NAMES = ["Magic", "Science", "Esotericism", "Common"]

## Advantages mapping for creature types.
const ADVANTAGES = {
	Type.MAGIC: Type.SCIENCE,
	Type.SCIENCE: Type.ESOTERICISM,
	Type.ESOTERICISM: Type.MAGIC,
}

## Creature data properties
## ID: Unique identifier for the creature
@export var id: String = ""
## Display name: Name of the creature to be displayed in the UI
@export var display_name: String = ""
## Type: The type of the creature (Magic, Science, Esotericism, or Common)
@export var creature_type: Type = Type.COMMON
## Portrait: The image representing the creature in the UI
@export var portrait: Texture2D
## Icon: The icon representing the creature in the UI
@export var icon: Texture2D

## Returns the display name of the creature's type.
func get_type_name() -> String:
	return TYPE_NAMES[creature_type]

## Returns true if this creature has an advantage over the other creature based on their types.
func has_advantage_over(other: CreatureData) -> bool:
	return ADVANTAGES.get(creature_type, -1) == other.creature_type
