class_name PlayerDamage

var _damage_taker: DamageTaker = null
var _damage_causer: DamageCauser = null

func _init(config: PlayerDamageConfig) -> void:
	_damage_taker = DamageTaker.from_config(config.damage_taker)
	
#	DEBUG
	#var damage_causer_config = DamageCauserConfig.new(0, config.damage_layers)
	var damage_causer_config = DamageCauserConfig.new(10, config.damage_layers)
	_damage_causer = DamageCauser.from_config(damage_causer_config)
