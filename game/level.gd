extends Node3D
class_name Level

signal environment_set(environment: GameplayEnviorment)
signal player_energy_set(energy: PlayerEnergyManager)
signal her_ship_set(her_ship: HerShip)
signal player_set(player: Player)
signal level_complete
signal background_camera_advance_requested

@export var enemy_particles: EnemyParticleEffects = null
@export var enemy_manager: EnemyManager = null
@export var bullet_manager: BulletManager = null
@export var background_camera_path: Array[BackgroundCameraPathVertex] = []

var _player: Player = null
var _her_ship: HerShip = null
var _environment: GameplayEnviorment = null
var _player_energy: PlayerEnergyManager = null

func _ready() -> void:
	Game.set_scene_tree(get_tree())
	Game.set_level(self)

func _exit_tree() -> void:
	Game.set_scene_tree(null)
	Game.set_level(null)
	
func get_player_energy() -> PlayerEnergyManager:
	return _player_energy

func set_player_energy(player_energy: PlayerEnergyManager) -> void:
	_player_energy = player_energy
	player_energy_set.emit(player_energy)
	
func get_player() -> Player:
	return _player

func set_player(player: Player) -> void:
	player_set.emit(player)
	_player = player
	
func set_her_ship(ship: HerShip) -> void:
	_her_ship = ship
	her_ship_set.emit(ship)

func get_her_ship() -> HerShip:
	return _her_ship

func get_environment() -> GameplayEnviorment:
	return _environment

func set_environment(environment: GameplayEnviorment) -> void:
	_environment = environment
	environment_set.emit(environment)

func declare_complete() -> void:
	level_complete.emit()
	
func request_background_camera_advancement() -> void:
	background_camera_advance_requested.emit()
	
