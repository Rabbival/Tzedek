extends Node
class_name PlayerMovementConfig

var rotation_duration: float
var time_to_full_dash_charge: float

func _init(
	provdied_rotation_duration: float,
	provdied_time_to_full_dash_charge: float
) -> void:
	self.rotation_duration = provdied_rotation_duration
	self.time_to_full_dash_charge = provdied_time_to_full_dash_charge
