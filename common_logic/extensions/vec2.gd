extends Node

static func extend(vec: Vector2, depth: float) -> Vector3:
	return Vector3(vec.x, depth, vec.y)
