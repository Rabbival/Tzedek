extends Resource
class_name PlayerMovementConfig

@export var rotation_duration: float
@export var time_to_full_dash_charge: float
@export var full_dash_velocity: float 

func _init(
	provdied_rotation_duration: float  = 0.06,
	provdied_time_to_full_dash_charge: float  = 1.0,
	provided_full_dash_velocity: float = 200.0
) -> void:
	self.rotation_duration = provdied_rotation_duration
	self.time_to_full_dash_charge = provdied_time_to_full_dash_charge
	self.full_dash_velocity = provided_full_dash_velocity
