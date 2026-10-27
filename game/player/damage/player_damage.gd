class_name PlayerDamage

var _damage_taker: DamageTaker = null
var _damage_causer: DamageCauser = null
var _max_damage: int = 0

func _init(_player: Player, config: PlayerDamageConfig) -> void:
	_damage_taker = DamageTaker.from_config(config.damage_taker)
	_max_damage = config.max_damage
	
	var damage_causer_config = DamageCauserConfig.new(0, config.damage_layers)
	_damage_causer = DamageCauser.from_config(damage_causer_config)

	_player.player_dashing_signal().connect(_on_player_dash)
	_player.charge_fraction_updated_signal().connect(_on_charge_fraction_update)

func _on_player_dash(fraction: float) -> void:
	_damage_causer._damage = int(float(_max_damage) * fraction)

func _on_charge_fraction_update(fraction: float) -> void:
	if fraction > 0.0:
		return 
		
	_damage_causer._damage = 0
