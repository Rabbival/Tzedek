extends Resource
class_name PlayerMovementConfig

@export var rotation_duration: float = 0.1
@export var velocity_damp_factor: float = 0.82
@export var dash_config: PlayerDashConfig = PlayerDashConfig.new()
@export var pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()

func _init(
	provdied_rotation_duration: float = 0.1,
	provided_velocity_damp_factor: float = 0.82,
	provided_dash_config: PlayerDashConfig = PlayerDashConfig.new(),
	provided_pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()
) -> void:
	self.rotation_duration = provdied_rotation_duration
	self.velocity_damp_factor = provided_velocity_damp_factor
	self.dash_config = provided_dash_config
	self.pull_to_center_config = provided_pull_to_center_config
