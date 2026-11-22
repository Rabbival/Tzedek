extends CharacterBody3D
class_name HerShip

@export_group("configs")
@export var damage_config: HerDamageConfig
@export var particle_emitter_config: HerShipParticleEmitterConfig
	
@export_group("nodes")
@export var mesh: MeshInstance3D = null
@export var collider: CollisionShape3D = null
@export var particle_emitter: HerShipParticleEmitter = null
@export var sounds_manager: HerShipSoundsManager = null

var _damage: HerShipDamage = null
var _signals: HerShipSignals = null

func _ready() -> void:
	_signals = HerShipSignals.new()
	
	_damage = HerShipDamage.new(
		self,
		damage_config
	)
	_signals.took_damage = _damage._damage_taker.took_damage
	_signals.healed = _damage._damage_taker.healed
	_damage._grace_period_maker.grace_period_toggled.connect(_on_grace_period_toggle)
	
	particle_emitter.configure(
		self,
		particle_emitter_config
	)
	sounds_manager.configure(
		self,
		_signals
	)
	
	Game.active_level_set.connect(_on_active_level_set)

func _on_grace_period_toggle(active: bool) -> void:
	set_collider_enabled(!active)
	
func set_collider_enabled(enabled: bool) -> void:
	collider.disabled = !enabled

func _on_active_level_set(level: Level) -> void:
	if level:
		level.set_her_ship(self)
		
func damage_taker() -> DamageTaker:
	return _damage._damage_taker

func signals() -> HerShipSignals:
	return _signals
