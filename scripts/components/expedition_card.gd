class_name ExpeditionCard
extends Button

## Expedition represented by this banner.
@export var data: ExpeditionData

@onready var _background: TextureRect = $background
@onready var _name_label: Label = $margin/content/name_lbl
@onready var _description_label: Label = $margin/content/description_lbl
@onready var _creatures: HBoxContainer = $margin/content/creatures
@onready var _items: HBoxContainer = $margin/content/items

func _ready() -> void:
	if data == null:
		return
	
	_background.texture  = data.banner_texture
	_name_label.text = data.display_name
	_description_label.text = data.description
	
	for creature: CreatureData in data.bestiary:
		if creature == null or data.bestiary[creature] <= 0.0:
			continue
	
		var icon: TextureRect = TextureRect.new()
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		if creature.icon != null:
			icon.texture = creature.icon
		else:
			icon.texture = creature.portrait
		
		_creatures.add_child(icon)
