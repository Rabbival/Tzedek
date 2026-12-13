extends GPUParticles3D
class_name PlayerCenterPullEffect

var _player: Player = null
var _her_ship: HerShip = null

func config(player: Player) -> void:
	_player = player
	Game.active_level_set.connect(_on_level_set)

func _on_level_set(level: Level) -> void:
	if level:
		level.her_ship_set.connect(func(ship: HerShip): _her_ship = ship)

func _physics_process(_delta: float) -> void:
	if !_her_ship:
		return
		
	position = _player.position
	var delta_from_ship := _player.position - _her_ship.position 
	rotation.z = delta_from_ship.signed_angle_to(
		Vector3.UP, 
		Vector3.FORWARD
	)
