class_name ItemRow
extends PanelContainer

## Item row

signal use_requested(item: ItemData)

@onready var _icon: TextureRect = $margin/hbox/icon
@onready var _name: Label = $margin/hbox/information/name
@onready var _description: Label = $margin/hbox/information/description
@onready var _quantity: Label = $margin/hbox/actions/quantity
@onready var _use_btn: Button = $margin/hbox/actions/use_btn

var _item: ItemData

func _ready() -> void:
	_use_btn.pressed.connect(_on_use_pressed)

func setup(item: ItemData, quantity: int, can_use: bool) -> void:
	_item = item
	_icon.texture = item.icon
	_name.text = item.display_name
	_description.text = item.description
	_quantity.text = "x %d"% quantity
	_use_btn.disabled = not can_use or quantity <= 0

func _on_use_pressed() -> void:
	use_requested.emit(_item)
