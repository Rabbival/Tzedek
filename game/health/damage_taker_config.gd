extends Resource
class_name DamageTakerConfig

@export var max_health: int = 0
@export var damage_layers: Array[DamageLayer.DamageLayer] = []
@export var starts_active: bool = true

func _init(
	provided_max_health: int = 0,
	provided_damage_layers: Array[DamageLayer.DamageLayer] = [],
	provided_starts_active: bool = true
) -> void:
	max_health = provided_max_health
	damage_layers = provided_damage_layers
	starts_active = provided_starts_active
