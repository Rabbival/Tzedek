extends Resource
class_name PlayerSoundsConfig

@export var cut_charge_fade_out_duration: float = 0.1
@export var max_dash_sound_volume: float = 0.8
@export var shield_sound_fade_out_duration: float = 0.1

func _init(
	provided_cut_charge_fade_out_duration: float = 0.1,
	provided_max_dash_sound_volume: float = 0.8,
	provided_shield_sound_fade_out_duration: float = 0.1
) -> void:
	cut_charge_fade_out_duration = provided_cut_charge_fade_out_duration
	max_dash_sound_volume = provided_max_dash_sound_volume
	shield_sound_fade_out_duration = provided_shield_sound_fade_out_duration
	
