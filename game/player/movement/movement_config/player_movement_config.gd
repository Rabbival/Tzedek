extends Resource
class_name PlayerMovementConfig

@export var velocity_damp_factor: float = 0.82
@export var dash_config: PlayerDashConfig = PlayerDashConfig.new()
@export var pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()
@export var mouse_follow_config: PlayerMouseFollowConfig = PlayerMouseFollowConfig.new()

func _init(
	provided_velocity_damp_factor: float = 0.82,
	provided_dash_config: PlayerDashConfig = PlayerDashConfig.new(),
	provided_pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new(),
	provided_mouse_follow_config: PlayerMouseFollowConfig = PlayerMouseFollowConfig.new()
) -> void:
	self.velocity_damp_factor = provided_velocity_damp_factor
	self.dash_config = provided_dash_config
	self.pull_to_center_config = provided_pull_to_center_config
	self.mouse_follow_config = provided_mouse_follow_config
