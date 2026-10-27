extends CharacterBody3D
class_name Player

@export_category("configs")
@export var movement_config: PlayerMovementConfig = null
@export var damage_config: PlayerDamageConfig = null
@export var force_field_config: PlayerForceFieldConfig = null
@export var particle_emitter_config: PlayerParticleEmitterConfig = null
@export var player_stretch_config: PlayerStretchConfig = null

@export_category("nodes")
@export var force_field: PlayerForceField = null
@export var particle_emitter: PlayerParticleEmitter = null
@export var mesh: MeshInstance3D = null

var _movement: PlayerMovement = null
var _damage: PlayerDamage = null
var _stretcher: PlayerStretcher = null

func _ready() -> void:
	_movement = PlayerMovement.new(
		self, 
		movement_config,
	)
	_damage = PlayerDamage.new(
		self, 
		damage_config
	)
	_stretcher = PlayerStretcher.new(
		self, 
		player_stretch_config
	)
	
	force_field.configure(self)
	particle_emitter.configure(self)

func _input(event: InputEvent) -> void:
	if get_viewport().is_input_handled():
		return
		
	_movement.handle_input(event)
	
func _process(delta: float) -> void:
	_movement.handle_process(delta)

func _physics_process(delta: float) -> void:
	_movement.handle_physics_process(delta)

func damage_causer() -> DamageCauser:
	return _damage._damage_causer

func charge_fraction_updated_signal() -> Signal:
	return _movement._dash_manager.charge_fraction_updated

func player_dashing_signal() -> Signal:
	return _movement._dash_manager.player_dashing
