extends Node
class_name PlayerParticleEmitter

@export_category("movement particle emitters")
@export var dash_charge_effect: GPUParticles3D = null
@export var dash_trail_effect: GPUParticles3D = null
@export var speed_showing_effect: GPUParticles3D = null

@export_category("damage particle emitters")
@export var damage_debris_effect: GPUParticles3D = null
@export var damage_energy_effect: GPUParticles3D = null

@export_category("other particle emitters")
@export var player_pull_effect: PlayerCenterPullEffect = null

var _config: PlayerParticleEmitterConfig = null
var _movement_particles: PlayerMovementParticles = null
var _damage_particles: PlayerDamageParticleEmitter = null
var _player_pull_particles: PlayerPullParticleEmitter = null

func configure(
	player: Player, 
	config: PlayerParticleEmitterConfig,
) -> void:
	_config = config
	_movement_particles = PlayerMovementParticles.new(
		player.signals(),
		config.movement_particles,
		dash_charge_effect,
		dash_trail_effect,
		speed_showing_effect
	)
	_damage_particles = PlayerDamageParticleEmitter.new(
		player,
		config.damage_particles,
		damage_debris_effect,
		damage_energy_effect
	)
	_player_pull_particles = PlayerPullParticleEmitter.new(
		player.signals(),
		player_pull_effect
	)
	player_pull_effect.config(player)
