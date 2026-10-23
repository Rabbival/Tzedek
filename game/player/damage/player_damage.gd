class_name PlayerDamage

var _damage_taker: DamageTaker = null
var _damage_causer: DamageCauser = null
var _max_damage: int = 0

func _init(config: PlayerDamageConfig) -> void:
	_damage_taker = DamageTaker.from_config(config.damage_taker)
	_max_damage = config.max_damage
	
	var damage_causer_config = DamageCauserConfig.new(0, config.damage_layers)
	_damage_causer = DamageCauser.from_config(damage_causer_config)

func set_damage_causer_by_fraction(fraction: float) -> void:
	_damage_causer._damage = int(float(_max_damage) * fraction)

func reset_damage_causer() -> void:
	_damage_causer._damage = 0
