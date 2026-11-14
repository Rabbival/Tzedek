extends Resource
class_name PlayerDashConfig

@export var time_to_full_charge: float = 0.7
@export var full_dash_velocity: float = 150.0
@export var dash_duration: float = 0.28
@export var time_scale_on_charge: float = 0.38
@export var time_scaling_on_charge_duration: float = 0.4
@export var time_scaling_on_dash_duration: float = 0.2
@export var dash_start_push_back_multiplier: float = 4.0
@export var dash_slope_power: float = 3.0
@export var energy_required_per_charge_second: float = 24.0

func _init(
	provided_time_to_full_charge: float = 0.7,
	provided_full_dash_velocity: float = 150.0,
	provided_dash_duration: float = 0.28,
	provided_time_scale_on_charge: float = 0.4,
	provided_time_scaling_on_charge_duration: float = 0.4,
	provided_time_scaling_on_dash_duration: float = 0.2,
	provided_dash_start_push_back_multiplier: float = 4.0,
	provided_dash_slope_power: float = 3.0,
	provided_energy_required_per_charge_second: float = 24.0
) -> void:
	time_to_full_charge = provided_time_to_full_charge
	full_dash_velocity = provided_full_dash_velocity
	dash_duration = provided_dash_duration
	time_scale_on_charge = provided_time_scale_on_charge
	time_scaling_on_charge_duration = provided_time_scaling_on_charge_duration
	time_scaling_on_dash_duration = provided_time_scaling_on_dash_duration
	dash_start_push_back_multiplier = provided_dash_start_push_back_multiplier
	dash_slope_power = provided_dash_slope_power
	energy_required_per_charge_second = provided_energy_required_per_charge_second
