extends Node3D
class_name HerShipParticleEmitter

@export_group("damage")
@export var damage_debris_effect: GPUParticles3D = null
@export var damage_energy_effect: GPUParticles3D = null
@export var ring_effect: GPUParticles3D = null

@export_group("connection")
@export var connection_effect: GPUParticles3D = null

var _config: HerShipParticleEmitterConfig = null
var _damage_particles: HerShipDamageParticleEmitter = null
var _connection_manager: ConnectionParticlesManager = null

func configure(
	her_ship: HerShip, 
	config: HerShipParticleEmitterConfig
) -> void:
	_config = config
	_damage_particles = HerShipDamageParticleEmitter.new(
		her_ship,
		config.damage_particles,
		damage_debris_effect,
		damage_energy_effect,
		ring_effect
	)
	Game.active_level_set.connect(_on_level_set)

func _on_level_set(level: Level) -> void:
	if level:
		_connection_manager = ConnectionParticlesManager.new(
			connection_effect,
			self,
			level.get_player()
		)

func _physics_process(delta: float) -> void:
	if _connection_manager:
		_connection_manager.handle_physics_process(delta)
