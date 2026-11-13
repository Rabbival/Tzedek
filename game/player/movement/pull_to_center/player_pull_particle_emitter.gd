class_name PlayerPullToCenterManager

signal applying_center_pull(pull: Vector2)

var _player: Player = null
var _her_ship: HerShip = null

var _config: PlayerCenterPullConfig = PlayerCenterPullConfig.new()

func _init(
	player: Player, 
	config: PlayerCenterPullConfig
) -> void:
	_player = player
	_config = config
	
	Game.active_level_set.connect(_on_level_set)

func _on_level_set(level: Level) -> void:
	if level:
		level.her_ship_set.connect(func(ship: HerShip): _her_ship = ship)

func handle_physics_process(_delta: float) -> void:
	if !_her_ship:
		return 
		
	var delta_to_ship = Vec3.truncate((_her_ship.position - _player.position))
	var pull_speed := _config.pull_speed_to_apply(delta_to_ship)
	if pull_speed.length() > 0.0:
		_player.velocity += Vec2.extend(pull_speed, 0.0)
		applying_center_pull.emit(pull_speed)
	else:
		applying_center_pull.emit(Vector2.ZERO)
