extends Resource
class_name PlayerForceFieldConfig

@export var lit_color: Color = Color.WHITE

func _init(
	provided_lit_color: Color = Color.WHITE
) -> void:
	lit_color = provided_lit_color * 5.0
