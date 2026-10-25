extends Resource
class_name PlayerDashConfig

@export var time_to_full_charge: float = 0.8
@export var full_dash_velocity: float = 100.0
@export var dash_duration: float = 0.4
@export var time_scale_on_charge: float = 0.2
@export var time_scaling_on_charge_duration: float = 0.4
@export var time_scaling_on_dash_duration: float = 0.2

func _init(
	provided_time_to_full_charge: float = 0.8,
	provided_full_dash_velocity: float = 100.0,
	provided_dash_duration: float = 0.4,
	provided_time_scale_on_charge: float = 0.2,
	provided_time_scaling_on_charge_duration: float = 0.4,
	provided_time_scaling_on_dash_duration: float = 0.2
) -> void:
	self.time_to_full_charge = provided_time_to_full_charge
	self.full_dash_velocity = provided_full_dash_velocity
	self.dash_duration = provided_dash_duration
	self.time_scale_on_charge = provided_time_scale_on_charge
	self.time_scaling_on_charge_duration = provided_time_scaling_on_charge_duration
	self.time_scaling_on_dash_duration = provided_time_scaling_on_dash_duration
