extends Resource
class_name EnemyDamageManagerConfig

@export var enemy_stun_duration: float = 0.4
@export var damage_taker_config: DamageTakerConfig = DamageTakerConfig.new()
@export var damage_visualizer_config: EnemyDamageVisualizerConfig = EnemyDamageVisualizerConfig.new()

func _init(
	provided_enemy_stun_duration: float = 0.4,
	provided_damage_taker_config: DamageTakerConfig = DamageTakerConfig.new(),
	provided_damage_visualizer_config: EnemyDamageVisualizerConfig = EnemyDamageVisualizerConfig.new()
) -> void:
	enemy_stun_duration = provided_enemy_stun_duration
	damage_taker_config = provided_damage_taker_config
	damage_visualizer_config = provided_damage_visualizer_config
