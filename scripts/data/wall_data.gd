class_name WallData
extends Resource

## Orthogonally adjacent cells separated by this wall.
@export var cell_a: Vector2i
@export var cell_b: Vector2i

## Checks whether the wall is situated in between two cells, in any order
func has(c1, c2 : Vector2i) -> bool :
	return (cell_a == c1 and cell_b == c2) or (cell_b == c1 and cell_a == c2)
