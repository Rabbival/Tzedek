extends Resource
class_name EnemyMovementConfig

const MOVEMENT_SPEED_MULTIPLIER: float = 60.0

@export var rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()
@export var movement_speed: float = 400.0
@export var close_enough_to_targert_distance: float = 10.0

func _init(
	provided_rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new(),
	provided_movement_speed: float = 400.0,
	provided_close_enough_to_targert_distance: float = 10.0
) -> void:
	rotation_maker_config = provided_rotation_maker_config
	movement_speed = provided_movement_speed
	close_enough_to_targert_distance = provided_close_enough_to_targert_distance
