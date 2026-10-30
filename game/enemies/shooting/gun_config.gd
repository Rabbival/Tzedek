extends Resource
class_name GunConfig

@export var bullet_scene: PackedScene = null
@export var shot_charge_duration: float = 1.0
@export var visual_charge_fraction: float = 0.8

func _init(
	provided_bullet_scene: PackedScene = null,
	provided_shot_charge_duration: float = 1.0,
	provided_visual_charge_fraction: float = 0.8
) -> void:
	bullet_scene = provided_bullet_scene
	shot_charge_duration = provided_shot_charge_duration
	visual_charge_fraction = provided_visual_charge_fraction

func warm_up_duration() -> float:
	return max_duration(true)

func max_duration(warm_up: bool) -> float:
	var factor = visual_charge_fraction
	if !warm_up:
		factor = (1.0 - visual_charge_fraction)
	return shot_charge_duration * factor
