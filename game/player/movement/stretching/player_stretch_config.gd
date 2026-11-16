extends Resource
class_name PlayerStretchConfig

@export var stretch_on_charge_duration: float = 0.1
@export var stretch_on_release_duration: float = 0.3
@export var stretch_on_max_charge: Vector2 = Vector2(1.2, 0.8)
@export var stretch_on_max_dash: Vector2 = Vector2(0.6, 1.6)

func _init(
	provided_stretch_on_charge_duration: float = 0.1,
	provided_stretch_on_release_duration: float = 0.3,
	provided_stretch_on_max_charge: Vector2 = Vector2(1.2, 0.8),
	provided_stretch_on_max_dash: Vector2 = Vector2(0.6, 1.6)
) -> void:
	stretch_on_charge_duration = provided_stretch_on_charge_duration
	stretch_on_release_duration = provided_stretch_on_release_duration
	stretch_on_max_charge = provided_stretch_on_max_charge
	stretch_on_max_dash = provided_stretch_on_max_dash
