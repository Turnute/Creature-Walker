extends Control

## Builds expedition cards and launches them

## Signals
signal expedition_selected(data: ExpeditionData)
signal back_requested

## Preloaded PackedScene for the expedition card
const CARD_SCENE: PackedScene = preload("res://scenes/components/ExpeditionCard.tscn")

## Exported array of ExpeditionData to be displayed as cards
@export var expeditions: Array[ExpeditionData] = []
@onready var _list: VBoxContainer = $margin/column/scroll/expeditions
@onready var _scroll: ScrollContainer = $margin/column/scroll
@onready var _back_btn: Button = $margin/column/back_btn

## Initializes the expedition selection screen.
func _ready() -> void:
	# Hide the scroll bar
	_scroll.get_v_scroll_bar().modulate = Color(0,0,0,0)
	# Connect back_btn to its signal
	_back_btn.pressed.connect(_on_back_pressed)
	# Load expeditions
	for data: ExpeditionData in expeditions:
		if data == null:
			continue
	
		var card: ExpeditionCard = CARD_SCENE.instantiate() as ExpeditionCard
		card.data = data
		card.pressed.connect(_on_card_pressed.bind(data))
		_list.add_child(card)

## Handles the event when an expedition card is pressed.
func _on_card_pressed(data: ExpeditionData) -> void:
	print("Selected expedition: ", data.display_name)
	expedition_selected.emit(data)

func _on_back_pressed() -> void:
	back_requested.emit()
