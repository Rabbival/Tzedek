extends Resource
class_name PlayerForceFieldConfig

@export var lit_color: Color = Color.WHITE
@export var max_alpha_change_duration: float = 0.4

func _init(
	provided_lit_color: Color = Color.WHITE,
	provided_max_alpha_change_duration: float = 0.4
) -> void:
	lit_color = provided_lit_color
	max_alpha_change_duration = provided_max_alpha_change_duration
