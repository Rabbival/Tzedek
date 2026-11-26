class_name DamageCauser

var _owner: Node3D = null
var _causes_damage_to: int = 0
var _damage: int = 0

func _init(owner: Node, damage: int, damage_layers: int) -> void:
	_owner = owner
	_damage = damage
	_causes_damage_to = damage_layers
	
static func from_config(owner: Node, config: DamageCauserConfig) -> DamageCauser:
	var summed_layers := 0
	for layer in config.causes_damage_to:
		summed_layers += layer
	return DamageCauser.new(owner, config.damage, summed_layers)
	
func get_damage() -> int:
	return _damage

func get_owner() -> Node3D:
	return _owner
