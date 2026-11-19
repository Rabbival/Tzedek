extends Resource
class_name PlayerSoundsConfig

@export var cut_charge_fade_out_duration: float = 0.1

func _init(
	provided_cut_charge_fade_out_duration: float = 0.1
) -> void:
	cut_charge_fade_out_duration = provided_cut_charge_fade_out_duration
