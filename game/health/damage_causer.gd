class_name DamageCauser

var _causes_damage_to: int = 0
var _damage: int = 0

func _init(damage: int, damage_layers: int) -> void:
	_damage = damage
	_causes_damage_to = damage_layers
	
static func from_config(config: DamageCauserConfig) -> DamageCauser:
	var summed_layers := 0
	for layer in config.causes_damage_to:
		summed_layers += layer
	return DamageCauser.new(config.damage, summed_layers)
	
func get_damage() -> int:
	return _damage
