extends Resource
class_name HerDamageConfig

@export var damage_layers: Array[DamageLayer.DamageLayer] = []
@export var damage_taker: DamageTakerConfig = DamageTakerConfig.new()
@export var flasher_config: DamageFlasherConfig = DamageFlasherConfig.new()
@export var hurt_signs_config: HurtSignManagerConfig = HurtSignManagerConfig.new()
@export var grace_period_config: GracePeriodConfig = GracePeriodConfig.new()
@export var time_freeze_when_taking_hit: float = 0.3
@export var death_duration: float = 0.8


func _init(
	provided_damage_layers: Array[DamageLayer.DamageLayer] = [],
	provided_damage_taker: DamageTakerConfig = DamageTakerConfig.new(),
	provided_flasher_config: DamageFlasherConfig = DamageFlasherConfig.new(),
	provided_hurt_signs_config: HurtSignManagerConfig = HurtSignManagerConfig.new(),
	provided_grace_period_config: GracePeriodConfig = GracePeriodConfig.new(),
	provided_time_freeze_when_taking_hit: float = 0.3,
	provided_death_duration: float = 0.8
) -> void:
	flasher_config.flash_duration = min(flasher_config.flash_duration, grace_period_config.duration)
	
	damage_layers = provided_damage_layers
	damage_taker = provided_damage_taker
	flasher_config = provided_flasher_config
	hurt_signs_config = provided_hurt_signs_config
	grace_period_config = provided_grace_period_config
	time_freeze_when_taking_hit = provided_time_freeze_when_taking_hit
	death_duration = provided_death_duration
