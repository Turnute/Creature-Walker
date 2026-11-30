extends Control

@export var compagnon_scene: PackedScene
@export var game_mode_scene: PackedScene

var active_scene: PackedScene
var active_node: Node

var swipe_start: Vector2
var swipe_threshold: float = 100.0


func _ready() -> void:
	loadScene(compagnon_scene)


func loadScene(scene: PackedScene) -> void:
	if active_node != null:
		active_node.queue_free()

	active_scene = scene
	active_node = scene.instantiate()
	add_child(active_node)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
		else:
			var swipe = event.position - swipe_start
			handleSwipe(swipe)


func handleSwipe(swipe: Vector2) -> void:
	## Ignore short or vertical swipes
	if abs(swipe.x) < swipe_threshold:
		return

	if abs(swipe.x) < abs(swipe.y):
		return

	## Swipe right
	if swipe.x > 0 and active_scene == compagnon_scene:
		loadScene(game_mode_scene)

	## Swipe left
	elif swipe.x < 0 and active_scene == game_mode_scene:
		loadScene(compagnon_scene)
