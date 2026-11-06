extends Resource
class_name EnemyDamageManagerConfig

@export var damage_taker_config: DamageTakerConfig = DamageTakerConfig.new()
@export var damage_visualizer_config: EnemyDamageVisualizerConfig = EnemyDamageVisualizerConfig.new()

func _init(
	provided_damage_taker_config: DamageTakerConfig = DamageTakerConfig.new(),
	provided_damage_visualizer_config: EnemyDamageVisualizerConfig = EnemyDamageVisualizerConfig.new()
) -> void:
	damage_taker_config = provided_damage_taker_config
	damage_visualizer_config = provided_damage_visualizer_config
