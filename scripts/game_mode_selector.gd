extends Control

signal expedition_requested

@onready var exp_btn: Button = $margin/grid/exp_btn

func _ready() -> void:
	exp_btn.pressed.connect(_on_exp_pressed)

func _on_exp_pressed() -> void:
	expedition_requested.emit()
