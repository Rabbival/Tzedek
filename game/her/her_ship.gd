extends CharacterBody3D
class_name HerShip

@export_category("configs")
@export var damage_config: HerDamageConfig
@export var particle_emitter_config: HerShipParticleEmitterConfig
	
@export_category("nodes")
@export var mesh: MeshInstance3D = null
@export var collider: CollisionShape3D = null
@export var particle_emitter: HerShipParticleEmitter = null

var _damage: HerShipDamage = null
var _signals: HerShipSignals = null

func _ready() -> void:
	_signals = HerShipSignals.new()
	
	_damage = HerShipDamage.new(
		self,
		damage_config
	)
	_signals.took_damage = _damage._damage_taker.took_damage
	
	particle_emitter.configure(
		self,
		particle_emitter_config
	)

func signals() -> HerShipSignals:
	return _signals
