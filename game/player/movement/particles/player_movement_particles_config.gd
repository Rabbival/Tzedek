extends Resource
class_name PlayerMovementParticlesConfig

@export var min_dash_charge_amount_ratio: float = 0.1
@export var max_dash_charge_fraction: float = 0.94
@export var min_dash_fraction_for_speed_particles: float = 0.4
@export var min_speed_particles_amount_ratio: float = 0.12
@export var trail_alpha_range: FloatRange = FloatRange.new()
@export var trail_size_range: FloatRange = FloatRange.new()

func _init(
	provided_min_dash_charge_amount_ratio: float = 0.2,
	provided_max_dash_charge_fraction: float = 0.94,
	provided_min_dash_fraction_for_speed_particles: float = 0.4,
	provided_min_speed_particles_amount_ratio: float = 0.1,
	provided_trail_alpha_range: FloatRange = FloatRange.new(),
	provided_trail_size_range: FloatRange = FloatRange.new()
	
) -> void:
	min_dash_charge_amount_ratio = provided_min_dash_charge_amount_ratio
	max_dash_charge_fraction = provided_max_dash_charge_fraction
	min_dash_fraction_for_speed_particles = provided_min_dash_fraction_for_speed_particles
	min_speed_particles_amount_ratio = provided_min_speed_particles_amount_ratio
	trail_alpha_range = provided_trail_alpha_range
	trail_size_range = provided_trail_size_range

func amount_ratio_from_charge(charge_fraction: float) -> float:
	var min_ratio := min_dash_charge_amount_ratio
	return min_ratio + charge_fraction * (1.0 - min_ratio)

func speed_particles_amount_ratio(charge_fraction: float) -> float:
	var min_for_particles := min_dash_fraction_for_speed_particles
	var delta_from_min := charge_fraction - min_for_particles
	if delta_from_min <= 0.0:
		return 0.0
	
	var full_range_length := 1.0 - min_for_particles
	var normalized_fraction := delta_from_min / full_range_length
	var squared := pow(normalized_fraction, 2)
	if squared < min_speed_particles_amount_ratio:
		return 0.0
		
	return squared
	
	
