extends Control

## This script manages the scene transitions between the companion scene, game mode selection scene, and expedition scene.
## It handles swipe gestures to navigate between scenes and manages the currently active scene and node.

## Exported PackedScenes for the different game scenes
@export var compagnon_scene: PackedScene
@export var game_mode_scene: PackedScene
@export var expedition_scene: PackedScene

## Variables to keep track of the currently active scene and node
var active_scene: PackedScene
var active_node: Node

## Variables for swipe gesture detection
var swipe_start: Vector2
var swipe_threshold: float = 100.0

## Variable to track the direction of the last swipe gesture. It helps determine if the user is swiping back to the previous scene.
var og: int = 0

## Called when the node enters the scene tree for the first time. Initializes the first scene to be displayed.
func _ready() -> void:
	loadScene(compagnon_scene)

## Loads the specified scene by freeing the current active node (if any), instantiating the new scene, and adding it as a child to the current node.
func loadScene(scene: PackedScene) -> void:
	if active_node != null:
		active_node.queue_free()

	active_scene = scene
	active_node = scene.instantiate()

	if scene == game_mode_scene:
		active_node.expedition_requested.connect(
			loadScene.bind(expedition_scene)
		)

	add_child(active_node)


## Handles input events, specifically touch events for swipe gestures.
## Detects the start and end of a swipe and calculates the swipe vector to determine the direction of the swipe.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
		else:
			var swipe = event.position - swipe_start
			handleSwipe(swipe)


## Handles swipe gestures to navigate between scenes based on the direction of the swipe.
func handleSwipe(swipe: Vector2) -> void:
	## Ignore short or vertical swipes
	if abs(swipe.x) < swipe_threshold:
		return

	if abs(swipe.x) < abs(swipe.y):
		return

	## From compagnon_scene
	if swipe.x != 0 and active_scene == compagnon_scene:
		if swipe.x < 0:
			og = -1
		elif swipe.x > 0:
			og = 1
		loadScene(game_mode_scene)

	## From game_mode_scene
	elif swipe.x != 0 and sign(swipe.x) == -1*sign(og) and active_scene == game_mode_scene:
		loadScene(compagnon_scene)
		og = 0
