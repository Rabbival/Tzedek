extends Resource
class_name DamageTakerConfig

@export var max_health: int = 0
@export var damage_layers: Array[DamageLayer.DamageLayer] = []

func _init(
	provided_max_health: int = 0,
	provided_damage_layers: Array[DamageLayer.DamageLayer] = []
) -> void:
	max_health = provided_max_health
	damage_layers = provided_damage_layers
