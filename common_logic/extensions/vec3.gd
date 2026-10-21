extends Node

static func truncate(vec: Vector3) -> Vector2:
	return Vector2(vec.x, vec.y)

static func with_depth(vec: Vector3, depth: float) -> Vector3:
	return Vector3(vec.x, vec.y, depth)
