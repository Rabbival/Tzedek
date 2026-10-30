extends Resource
class_name EnemyShootingConfig

@export var bullet_scene: PackedScene = null
@export var shot_charge_duration: float = 1.0
@export var rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()

func _init(
	provided_bullet_scene: PackedScene = null,
	provided_shot_charge_duration: float = 1.0,
	provided_rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()
) -> void:
	bullet_scene = provided_bullet_scene
	shot_charge_duration = provided_shot_charge_duration
	rotation_maker_config = provided_rotation_maker_config
