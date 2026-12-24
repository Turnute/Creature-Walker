extends Control

## This script manages the scene transitions between the companion scene, game mode selection scene, and expedition scene.
## It handles swipe gestures to navigate between scenes and manages the currently active scene and node.

## Exported PackedScenes for the different game scenes
@export var companion_scene: PackedScene
@export var game_mode_scene: PackedScene
@export var expedition_scene: PackedScene
@export var expedition_selection_scene: PackedScene
@export var box_scene: PackedScene
@export var bag_scene: PackedScene
@export var options_scene: PackedScene

## Variables to keep track of the currently active scene and node
var active_scene: PackedScene
var active_node: Node

## Variables for swipe gesture detection
var swipe_start: Vector2
var swipe_threshold: float = 100.0
## Swipe that opened the menu: -1 left, 1 right, 0 none.
var _last_swipe_direction: int = 0

var previous_scene: PackedScene

## Initializes the first scene to be displayed.
func _ready() -> void:
	_load_scene(companion_scene)

## Loads the specified scene by freeing the current active node (if any), instantiating the new scene, and adding it as a child to the current node.
func _load_scene(scene: PackedScene, data: ExpeditionData = null) -> void:
	if active_node != null:
		active_node.queue_free()

	previous_scene = active_scene
	active_scene = scene
	active_node = scene.instantiate()

	if scene == game_mode_scene:
		active_node.expedition_requested.connect(_load_scene.bind(expedition_selection_scene))
		active_node.box_requested.connect(_load_scene.bind(box_scene))
		active_node.bag_requested.connect(_load_scene.bind(bag_scene))
		active_node.options_requested.connect(_load_scene.bind(options_scene))
	if scene == expedition_selection_scene:
		active_node.expedition_selected.connect(_load_expedition)
		active_node.back_requested.connect(_load_scene.bind(game_mode_scene))

	if scene == expedition_scene:
		if data != null:
			active_node.set("_data", data)

		active_node.expedition_finished.connect(
			_load_scene.bind(companion_scene)
		)
	
	if scene == box_scene:
		active_node.back_requested.connect(_load_scene.bind(game_mode_scene))

	add_child(active_node)


## Handles input events, specifically touch events for swipe gestures.
## Detects the start and end of a swipe and calculates the swipe vector to determine the direction of the swipe.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
		else:
			var swipe = event.position - swipe_start
			_handle_swipe(swipe)


## Handles swipe gestures to navigate between scenes based on the direction of the swipe.
func _handle_swipe(swipe: Vector2) -> void:
	## Ignore short or vertical swipes
	if abs(swipe.x) < swipe_threshold:
		return

	if abs(swipe.x) < abs(swipe.y):
		return

	## From compagnon_scene
	if swipe.x != 0 and active_scene == companion_scene:
		if swipe.x < 0:
			_last_swipe_direction = -1
		elif swipe.x > 0:
			_last_swipe_direction = 1
		_load_scene(game_mode_scene)

	## From game_mode_scene
	elif swipe.x != 0 and sign(swipe.x) == -1*sign(_last_swipe_direction) and active_scene == game_mode_scene:
		_load_scene(companion_scene)
		_last_swipe_direction = 0
	
	## From the expedition selection scene
	if swipe.x != 0 and swipe.y > -10 and swipe.y < 10 and active_scene == expedition_selection_scene:
		_load_scene(game_mode_scene)

		## From the bag scene: go back to wherever we came from
	if swipe.x != 0 and swipe.y > -10 and swipe.y < 10 and active_scene == bag_scene:
		_load_scene(previous_scene)
		return

## Loads the expedition scene with the provided ExpeditionData. 
func _load_expedition(data: ExpeditionData):
	_load_scene(expedition_scene, data)
