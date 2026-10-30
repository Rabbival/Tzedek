extends Resource
class_name EnemyShootingConfig

@export var rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new()
@export var gun_config: GunConfig = GunConfig.new()

func _init(
	provided_rotation_maker_config: RotationTweenMakerConfig = RotationTweenMakerConfig.new(),
	provided_gun_config: GunConfig = GunConfig.new()
) -> void:
	rotation_maker_config = provided_rotation_maker_config
	gun_config = provided_gun_config
