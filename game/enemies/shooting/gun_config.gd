extends Resource
class_name GunConfig

@export var bullet_scene: PackedScene = null
@export var shot_charge_duration: float = 1.0

func _init(
	provided_bullet_scene: PackedScene = null,
	provided_shot_charge_duration: float = 1.0,
) -> void:
	bullet_scene = provided_bullet_scene
	shot_charge_duration = provided_shot_charge_duration
