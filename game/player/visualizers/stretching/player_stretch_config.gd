extends Resource
class_name PlayerStretchConfig

@export var stretch_on_charge_duration: float = 0.1
@export var stretch_on_release_duration: float = 0.3
@export var min_stretch: float = 0.7
@export var max_stretch: float = 1.8

func _init(
	provided_stretch_on_charge_duration: float = 0.1,
	provided_stretch_on_release_duration: float = 0.3,
	provided_min_stretch: float = 0.7,
	provided_max_stretch: float = 1.8
) -> void:
	stretch_on_charge_duration = provided_stretch_on_charge_duration
	stretch_on_release_duration = provided_stretch_on_release_duration
	min_stretch = provided_min_stretch
	max_stretch = provided_max_stretch
