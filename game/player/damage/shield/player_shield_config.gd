extends Resource
class_name PlayerShieldConfig

@export var shield_fade_duration: float = 0.2
@export var max_shield_alpha: float = 0.8
@export var shield_indicator_fade_duration: float = 0.3
@export var shield_indicator_target_scale: float = 1.8
@export var shield_indicator_intial_alpha: float = 0.4

func _init(
	provided_shield_fade_duration: float = 0.2,
	provided_max_shield_alpha: float = 0.8,
	provided_shield_indicator_fade_duration: float = 0.3,
	provided_shield_indicator_target_scale: float = 1.8,
	provided_shield_indicator_intial_alpha: float = 0.4
) -> void:
	shield_fade_duration = provided_shield_fade_duration
	max_shield_alpha = provided_max_shield_alpha
	shield_indicator_fade_duration = provided_shield_indicator_fade_duration
	shield_indicator_target_scale = provided_shield_indicator_target_scale
	shield_indicator_intial_alpha = provided_shield_indicator_intial_alpha
