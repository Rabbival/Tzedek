extends Node3D
class_name Level

signal player_set(player: Player)

signal environment_set(environment: GameplayEnviorment)

@export var enemy_particles: EnemyParticleEffects = null

var _player: Player = null
var _environment: GameplayEnviorment = null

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

func get_environment() -> GameplayEnviorment:
	return _environment

func set_environment(environment: GameplayEnviorment) -> void:
	_environment = environment
	environment_set.emit(environment)
