extends Resource
class_name PlayerMovementConfig

@export var rotation_duration: float
@export var time_to_full_dash_charge: float
@export var full_dash_velocity: float 
@export var velocity_damp_factor: float
@export var dash_duration: float
@export var pull_to_center_config: PlayerCenterPullConfig

func _init(
	provdied_rotation_duration: float  = 0.06,
	provdied_time_to_full_dash_charge: float  = 1.0,
	provided_full_dash_velocity: float = 100.0,
	provided_velocity_damp_factor: float = 0.8,
	provided_dash_duration: float = 0.4,
	provided_pull_to_center_config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()
) -> void:
	self.rotation_duration = provdied_rotation_duration
	self.time_to_full_dash_charge = provdied_time_to_full_dash_charge
	self.full_dash_velocity = provided_full_dash_velocity
	self.velocity_damp_factor = provided_velocity_damp_factor
	self.dash_duration = provided_dash_duration
	self.pull_to_center_config = provided_pull_to_center_config
