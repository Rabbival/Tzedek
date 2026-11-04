extends Resource
class_name Constraints2D

var max_x: float = 1.0
var min_x: float = -1.0
var max_y: float = 1.0
var min_y: float = -1.0

func _init(
	provided_max_x: float = 1.0,
	provided_min_x: float = -1.0,
	provided_max_y: float = 1.0,
	provided_min_y: float = -1.0
) -> void:
	max_x = provided_max_x
	min_x = provided_min_x
	max_y = provided_max_y
	min_y = provided_min_y
	
static func from_rectangle_size(size: Vector2) -> Constraints2D:
	var half_size := size / 2
	var constraints := Constraints2D.new(
		half_size.x,
		-half_size.x,
		half_size.y,
		-half_size.y
	)
	return constraints
	
func clamp(clamp_me: Vector2) -> Vector2:
	clamp_me.x = clampf(clamp_me.x, min_x, max_x)
	clamp_me.y = clampf(clamp_me.y, min_y, max_y)
	return clamp_me
	
func _to_string() -> String:
	return "[Constraints2D: max_x: %f, min_x: %f, max_y: %f, min_y: %f]" % [max_x, min_x, max_y, min_y]
