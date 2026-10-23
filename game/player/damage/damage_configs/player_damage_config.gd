extends Resource
class_name PlayerDamageConfig

@export var damage_layers: Array[DamageLayer.DamageLayer] = []
@export var damage_taker: DamageTakerConfig = null


func _init(
	provided_damage_layers: Array[DamageLayer.DamageLayer] = [],
	provided_damage_taker: DamageTakerConfig = DamageTakerConfig.new()
) -> void:
	damage_layers = provided_damage_layers
	damage_taker = provided_damage_taker
