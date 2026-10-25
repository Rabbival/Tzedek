extends Resource
class_name PlayerParticleEmitterConfig

@export var min_dash_charge_amount_ratio: float = 0.2
@export var max_dash_charge_fraction: float = 0.94

func _init(
	provided_min_dash_charge_amount_ratio: float = 0.2,
	provided_max_dash_charge_fraction: float = 0.94
) -> void:
	min_dash_charge_amount_ratio = provided_min_dash_charge_amount_ratio
	max_dash_charge_fraction = provided_max_dash_charge_fraction

func amount_ratio_from_charge(charge_fraction: float) -> float:
	var min_ratio = min_dash_charge_amount_ratio
	return min_ratio + charge_fraction * (1.0 - min_ratio)
