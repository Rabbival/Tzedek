extends Resource
class_name GunConfig

@export var bullet_type: BulletType.Type = BulletType.Type.TEST
@export var preferred_distance: FloatRange = FloatRange.new()
@export var shot_charge_duration: float = 2.0
@export var visual_charge_fraction: float = 0.8

func _init(
	provided_bullet_type: BulletType.Type = BulletType.Type.TEST,
	provided_preferred_distance: FloatRange = FloatRange.new(),
	provided_shot_charge_duration: float = 2.0,
	provided_visual_charge_fraction: float = 0.8
) -> void:
	bullet_type = provided_bullet_type
	preferred_distance = provided_preferred_distance
	shot_charge_duration = provided_shot_charge_duration
	visual_charge_fraction = provided_visual_charge_fraction

func warm_up_duration() -> float:
	return max_duration(true)

func max_duration(warm_up: bool) -> float:
	var factor := (
		visual_charge_fraction if warm_up 
		else (1.0 - visual_charge_fraction)
	)
	return shot_charge_duration * factor
