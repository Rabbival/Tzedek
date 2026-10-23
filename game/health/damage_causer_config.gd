extends Resource
class_name DamageCauserConfig

@export var damage: int = 0
@export var causes_damage_to: Array[DamageLayer.DamageLayer] = []

func _init(
	provided_damage: int = 0,
	provided_causes_damage_to: Array[DamageLayer.DamageLayer] = []
) -> void:
	damage = provided_damage
	causes_damage_to = provided_causes_damage_to
