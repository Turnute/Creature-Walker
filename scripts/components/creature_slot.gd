class_name CreatureSlot
extends PanelContainer

## Displays the creature icon, handles access to its details and team selection

@onready var _icon: TextureRect = $icon
@export var _data: CapturedCreatureData

func _ready() -> void:
	if _data != null:
		_icon.texture = _data.species.icon
