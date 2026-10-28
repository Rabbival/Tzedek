extends Resource
class_name PlayerShieldConfig

@export var shield_fade_duration: float = 0.2
@export var max_shield_alpha: float = 0.8

func _init(
	provided_shield_fade_duration: float = 0.2,
	provided_max_shield_alpha: float = 0.8
) -> void:
	shield_fade_duration = provided_shield_fade_duration
	max_shield_alpha = provided_max_shield_alpha
