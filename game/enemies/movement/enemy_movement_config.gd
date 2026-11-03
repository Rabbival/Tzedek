extends Resource
class_name EnemyMovementConfig

@export var rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()

func _init(
	provided_rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new(),
) -> void:
	rotation_maker_config = provided_rotation_maker_config
