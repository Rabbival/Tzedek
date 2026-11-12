extends GPUParticles3D
class_name PlayerCenterPullEffect

var _player: Player = null

func config(player: Player) -> void:
	_player = player

func _physics_process(_delta: float) -> void:
	position = _player.position
#	TODO: figure out rotation, see puller code
