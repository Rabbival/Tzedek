extends Resource
class_name PlayerDamageConfig

@export var damage_layers: Array[DamageLayer.DamageLayer] = []
@export var damage_taker: DamageTakerConfig = null
@export var max_damage: int = 30
@export var charged_enough_to_shield: float = 0.7
@export var time_freeze_on_player_taking_hit: float = 0.3
@export var flasher_config: PlayerDamageFlasherConfig = PlayerDamageFlasherConfig.new()

func _init(
	provided_damage_layers: Array[DamageLayer.DamageLayer] = [],
	provided_damage_taker: DamageTakerConfig = DamageTakerConfig.new(),
	provided_max_damage: int = 30,
	provided_charged_enough_to_shield: float = 0.7,
	provided_time_freeze_on_player_taking_hit: float = 0.3,
	provided_flasher_config: PlayerDamageFlasherConfig = PlayerDamageFlasherConfig.new(),
) -> void:
	damage_layers = provided_damage_layers
	damage_taker = provided_damage_taker
	max_damage = provided_max_damage
	charged_enough_to_shield = provided_charged_enough_to_shield
	time_freeze_on_player_taking_hit = provided_time_freeze_on_player_taking_hit
	flasher_config = provided_flasher_config
