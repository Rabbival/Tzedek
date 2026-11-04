extends Resource
class_name EnemyMovementConfig

@export var rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()
@export var movement_speed: float = 20.0

func _init(
	provided_rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new(),
	provided_movement_speed: float = 20.0
) -> void:
	rotation_maker_config = provided_rotation_maker_config
	movement_speed = provided_movement_speed
