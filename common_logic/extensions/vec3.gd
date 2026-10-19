extends Node

static func truncate(vec: Vector3) -> Vector2:
	return Vector2(vec.x, vec.y)

static func with_y(vec: Vector3, y: float) -> Vector3:
	return Vector3(vec.x, y, vec.z)
