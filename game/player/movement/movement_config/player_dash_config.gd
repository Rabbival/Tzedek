extends Resource
class_name PlayerDashConfig

@export var time_to_full_charge: float = 1.0
@export var time_to_full_charge_on_focus: float = 0.4
@export var full_dash_velocity: float = 180.0
@export var dash_duration: float = 0.3
@export var time_scale_on_charge: float = 0.32
@export var time_scale_on_charge_mid_movement: float = 0.1
@export var time_scaling_on_charge_duration: float = 0.3
@export var time_scaling_on_charge_duration_mid_movement: float = 0.1
@export var time_scaling_on_dash_duration: float = 0.2
@export var dash_start_push_back_multiplier: float = 4.0
@export var dash_slope_power: float = 3.0
@export var energy_required_for_full_charge: float = 40.0
@export var vector_threshold_for_charge_on_controller: float = 0.4

func _init(
	provided_time_to_full_charge: float = 1.0,
	provided_time_to_full_charge_on_focus: float = 0.4,
	provided_full_dash_velocity: float = 180.0,
	provided_dash_duration: float = 0.3,
	provided_time_scale_on_charge: float = 0.32,
	provided_time_scale_on_charge_mid_movement: float = 0.1,
	provided_time_scaling_on_charge_duration: float = 0.3,
	provided_time_scaling_on_charge_duration_mid_movement: float = 0.1,
	provided_time_scaling_on_dash_duration: float = 0.2,
	provided_dash_start_push_back_multiplier: float = 4.0,
	provided_dash_slope_power: float = 3.0,
	provided_energy_required_for_full_charge: float = 40.0,
	provided_vector_threshold_for_charge_on_controller: float = 0.4
) -> void:
	time_to_full_charge = provided_time_to_full_charge
	time_to_full_charge_on_focus = provided_time_to_full_charge_on_focus
	full_dash_velocity = provided_full_dash_velocity
	dash_duration = provided_dash_duration
	time_scale_on_charge = provided_time_scale_on_charge
	time_scale_on_charge_mid_movement = provided_time_scale_on_charge_mid_movement
	time_scaling_on_charge_duration = provided_time_scaling_on_charge_duration
	time_scaling_on_charge_duration_mid_movement = provided_time_scaling_on_charge_duration_mid_movement
	time_scaling_on_dash_duration = provided_time_scaling_on_dash_duration
	dash_start_push_back_multiplier = provided_dash_start_push_back_multiplier
	dash_slope_power = provided_dash_slope_power
	energy_required_for_full_charge = provided_energy_required_for_full_charge
	vector_threshold_for_charge_on_controller = provided_vector_threshold_for_charge_on_controller

func energy_required_for_tick(
	delta_time: float, 
	mid_movement: bool
) -> float:
	var full = (
		time_to_full_charge_on_focus if mid_movement 
		else time_to_full_charge
	)
	return (energy_required_for_full_charge / full) * delta_time
