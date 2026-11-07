extends Resource
class_name PlayerDamageConfig

@export var damage_layers: Array[DamageLayer.DamageLayer] = []
@export var damage_taker: DamageTakerConfig = DamageTakerConfig.new()
@export var flasher_config: DamageFlasherConfig = DamageFlasherConfig.new()
@export var hurt_signs_config: HurtSignManagerConfig = HurtSignManagerConfig.new()
@export var grace_period_config: GracePeriodConfig = GracePeriodConfig.new()
@export var max_shake_on_hit: ScreenShakeConfig = ScreenShakeConfig.new()
@export var max_health_reduction_factor_for_shake: float = 0.2
@export var max_damage: int = 30
@export var charged_enough_to_shield: float = 0.7
@export var time_freeze_on_player_taking_hit: float = 0.3
@export var player_death_duration: float = 0.8


func _init(
	provided_damage_layers: Array[DamageLayer.DamageLayer] = [],
	provided_damage_taker: DamageTakerConfig = DamageTakerConfig.new(),
	provided_flasher_config: DamageFlasherConfig = DamageFlasherConfig.new(),
	provided_hurt_signs_config: HurtSignManagerConfig = HurtSignManagerConfig.new(),
	provided_grace_period_config: GracePeriodConfig = GracePeriodConfig.new(),
	provided_max_shake_on_hit: ScreenShakeConfig = ScreenShakeConfig.new(),
	provided_max_health_reduction_factor_for_shake: float = 0.2,
	provided_max_damage: int = 30,
	provided_charged_enough_to_shield: float = 0.7,
	provided_time_freeze_on_player_taking_hit: float = 0.3,
	provided_player_death_duration: float = 0.8
) -> void:
	flasher_config.flash_duration = min(flasher_config.flash_duration, grace_period_config.duration)
	
	damage_layers = provided_damage_layers
	
	damage_taker = provided_damage_taker
	flasher_config = provided_flasher_config
	hurt_signs_config = provided_hurt_signs_config
	grace_period_config = provided_grace_period_config
	max_shake_on_hit = provided_max_shake_on_hit
	
	max_health_reduction_factor_for_shake = provided_max_health_reduction_factor_for_shake
	max_damage = provided_max_damage
	charged_enough_to_shield = provided_charged_enough_to_shield
	time_freeze_on_player_taking_hit = provided_time_freeze_on_player_taking_hit
	player_death_duration = provided_player_death_duration
