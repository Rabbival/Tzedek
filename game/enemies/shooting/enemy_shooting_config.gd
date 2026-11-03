extends Resource
class_name EnemyShootingConfig

@export var gun_config: GunConfig = GunConfig.new()

func _init(
	provided_gun_config: GunConfig = GunConfig.new()
) -> void:
	gun_config = provided_gun_config
