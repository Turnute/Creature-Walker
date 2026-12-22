class_name ExpeditionCard
extends Button

## Expedition represented by this banner.
@export var data: ExpeditionData

## UI elements
@onready var _background: TextureRect = $background
@onready var _name_label: Label = $margin/content/name_lbl
@onready var _description_label: Label = $margin/content/description_lbl
## Containers for creatures and items
@onready var _creatures: HBoxContainer = $margin/content/creatures
@onready var _items: HBoxContainer = $margin/content/items

## Initializes the expedition card with the provided data.
func _ready() -> void:
	if data == null:
		return
	
	_background.texture  = data.banner_texture
	_name_label.text = data.display_name
	_description_label.text = data.description
	
	# Adding creatures
	for creature: CreatureData in data.bestiary:
		if creature == null or data.bestiary[creature] <= 0.0:
			continue
		if creature.icon != null:
			_add_icon(_creatures, creature.icon, Vector2(32, 32))
		else:
			_add_icon(_creatures, creature.portrait, Vector2(32, 32))
	# Adding items
	for item: ItemData in data.items:
		if item == null or data.items[item] <= 0.0:
			continue
		if item.icon != null:
			_add_icon(_items, item.icon, Vector2(16, 16))

## Adds an icon to the specified container with the given texture and size.
func _add_icon(container: HBoxContainer, texture: Texture2D, icon_size: Vector2) -> void:
	var _icon: TextureRect = TextureRect.new()
	_icon.custom_minimum_size = icon_size
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.texture = texture
	container.add_child(_icon)
