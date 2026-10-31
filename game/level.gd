extends Node3D
class_name Level

signal player_set(player: Player)

@export var enemy_particles: EnemyParticleEffects = null

var _player: Player = null

func _ready() -> void:
	Game.set_scene_tree(get_tree())
	Game.set_level(self)

func _exit_tree() -> void:
	Game.set_scene_tree(null)
	Game.set_level(null)

func get_player() -> Player:
	return _player

func set_player(player: Player) -> void:
	_player = player
	player_set.emit(player)
