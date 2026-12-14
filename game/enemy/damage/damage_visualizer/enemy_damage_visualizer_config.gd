extends Resource
class_name EnemyDamageVisualizerConfig

@export var hurt_sign_manager_config: HurtSignManagerConfig = HurtSignManagerConfig.new()
@export var flash_color_on_hurt: Color = Color.WHITE
@export var damage_taken_flash_duration: float = 0.1
@export var hurt_particle_amount_factor_power: float = 2.0
@export var time_freeze_on_hit_max_duration: float = 0.05

func _init(
	provided_hurt_sign_manager_config: HurtSignManagerConfig = HurtSignManagerConfig.new(),
	provided_flash_color_on_hurt: Color = Color.WHITE,
	provided_damage_taken_flash_duration: float = 0.1,
	provided_hurt_particle_amount_factor_power: float = 2.0,
	provided_time_freeze_on_hit_max_duration: float = 0.05,
) -> void:
	hurt_sign_manager_config = provided_hurt_sign_manager_config
	flash_color_on_hurt = provided_flash_color_on_hurt
	damage_taken_flash_duration = provided_damage_taken_flash_duration
	hurt_particle_amount_factor_power = provided_hurt_particle_amount_factor_power
	time_freeze_on_hit_max_duration = provided_time_freeze_on_hit_max_duration
	
