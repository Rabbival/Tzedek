extends Resource
class_name PlayerMovementConfig

@export var velocity_damp_factor: float = 0.93
@export var velocity_damp_factor_when_charging: float = 0.6
@export var dash_config: PlayerDashConfig = PlayerDashConfig.new()
@export var pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()
@export var rotation_tween_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()

func _init(
	provided_velocity_damp_factor: float = 0.93,
	provided_velocity_damp_factor_when_charging: float = 0.6,
	provided_dash_config: PlayerDashConfig = PlayerDashConfig.new(),
	provided_pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new(),
	provided_rotation_tween_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()
) -> void:
	velocity_damp_factor = provided_velocity_damp_factor
	velocity_damp_factor_when_charging = provided_velocity_damp_factor_when_charging
	dash_config = provided_dash_config
	pull_to_center_config = provided_pull_to_center_config
	rotation_tween_maker_config = provided_rotation_tween_maker_config
