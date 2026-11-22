extends Resource
class_name PlayerForceFieldConfig

@export var lit_color: Color = Color.WHITE
@export var max_alpha_change_duration: float = 0.4
@export var velocity_applied_to_enemies_multiplier: float = 1.4

func _init(
	provided_lit_color: Color = Color.WHITE,
	provided_max_alpha_change_duration: float = 0.4,
	provided_velocity_applied_to_enemies_multiplier: float = 1.4
) -> void:
	lit_color = provided_lit_color
	max_alpha_change_duration = provided_max_alpha_change_duration
	velocity_applied_to_enemies_multiplier = provided_velocity_applied_to_enemies_multiplier
