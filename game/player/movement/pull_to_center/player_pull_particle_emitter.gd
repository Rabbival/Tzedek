class_name PlayerPullToCenterManager

signal applying_center_pull(pull: Vector2)

var _player: Player = null

var _config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()

func _init(player: Player, config: PlayerCenterPullConfig) -> void:
	_player = player
	_config = config

func handle_physics_process(_delta: float) -> void:
	var player_location = Vec3.truncate(_player.position)
	var pull_speed := _config.pull_speed_to_apply(player_location)
	if pull_speed.length() > 0.0:
		_player.velocity += Vec2.extend(pull_speed, 0.0)
		applying_center_pull.emit(pull_speed)
	else:
		applying_center_pull.emit(Vector2.ZERO)
