class_name CreatureSlot
extends PanelContainer

## Displays the creature icon, handles access to its details and team selection

const FAV_TEXTURE: Texture2D = preload("res://sprites/creatures/marks/fav.png")

@onready var _icon: TextureRect = $icon
@onready var _mark: TextureRect = $mark
@onready var _fav: TextureRect = $fav

@export var _data: CapturedCreatureData


func _ready() -> void:
	if _data == null:
		return
	
	_icon.texture = _data.species.icon
	_mark.texture = _data.get_mark_texture()
	if _data.favorite:
		_fav.texture = FAV_TEXTURE
