extends Resource
class_name HerShipDamageParticlesConfig

@export var amount_ratio_multiplier: float = 2.0

func _init(
	provided_amount_ratio_multiplier: float = 2.0
) -> void:
	amount_ratio_multiplier = provided_amount_ratio_multiplier
