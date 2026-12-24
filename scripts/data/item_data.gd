class_name ItemData
extends Resource

enum Category { HEAL, DAMAGE, CAPTURE, EXPEDITION }

@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var categories: Array[Category]
