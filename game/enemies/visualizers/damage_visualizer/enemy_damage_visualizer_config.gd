extends Resource
class_name EnemyDamageVisualizerConfig

@export var damage_taken_flash_duration: float = 0.1
@export var hurt_particle_amount_factor_power: float = 2.0
@export var time_freeze_on_hit_max_duration: float = 0.08

func _init(
	provided_damage_taken_flash_duration: float = 0.1,
	provided_hurt_particle_amount_factor_power: float = 2.0,
	provided_time_freeze_on_hit_max_duration: float = 0.08
) -> void:
	damage_taken_flash_duration = provided_damage_taken_flash_duration
	hurt_particle_amount_factor_power = provided_hurt_particle_amount_factor_power
	time_freeze_on_hit_max_duration = provided_time_freeze_on_hit_max_duration
