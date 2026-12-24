class_name Chest
extends Button

## Chest node that can be opened to reveal an item or nothing.

## Nodes
@onready var _visual : TextureRect = $visual
@onready var _item: TextureRect = $item
@onready var _animations: AnimationPlayer = $animations

## Textures
@export var empty_texture : Texture2D
@export var found_texture : Texture2D
@onready var _closed_texture: Texture2D = _visual.texture

## Whether this chest has been opened or not.
var opened : bool = false

## Opens this chest and displays its contents.
func open(item: ItemData = null) -> void:
	if opened:
		return
	
	_animations.stop()
	opened = true
	disabled = true
	if item != null:
		_visual.texture = found_texture
		_item.texture = item.icon
	else:
		_visual.texture = empty_texture

## Plays a reaction, or restores the closed appearance for an empty name
func react(animation_name : String) -> void:
	if opened:
		return
	
	_animations.stop()
	_visual.texture = _closed_texture
	
	if not animation_name.is_empty():
		_animations.play(animation_name)
