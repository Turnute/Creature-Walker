class_name CapturedCreatureData
extends Resource

enum Mark {NONE, CROSS, SQUARE, TRIANGLE, CIRCLE}
const MARK_TEXTURES: Dictionary[Mark, Texture2D] = {
	Mark.CROSS: preload("res://sprites/creatures/marks/cross.png"),
	Mark.SQUARE: preload("res://sprites/creatures/marks/square.png"),
	Mark.TRIANGLE: preload("res://sprites/creatures/marks/triangle.png"),
	Mark.CIRCLE: preload("res://sprites/creatures/marks/circle.png"),
}

@export var instance_id: String = ""
@export var surname: String = ""
@export var species: CreatureData
@export var favorite: bool
@export var mark: Mark
@export var custom_tag: Array[String]

func get_mark_texture() -> Texture2D:
	return MARK_TEXTURES.get(mark)
