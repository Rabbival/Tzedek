extends CharacterBody3D
class_name Player

@export_group("configs")
@export var movement_config: PlayerMovementConfig = null
@export var damage_config: PlayerDamageConfig = null
@export var force_field_config: PlayerForceFieldConfig = null
@export var particle_emitter_config: PlayerParticleEmitterConfig = null
@export var player_stretch_config: PlayerStretchConfig = null
@export var player_shield_config: PlayerShieldConfig = null
@export var blast_config: PlayerBlastAreaConfig = null
@export var sounds_config: PlayerSoundsConfig = null

@export_group("nodes")
@export var force_field: PlayerForceField = null
@export var particle_emitter: PlayerParticleEmitter = null
@export var shield: PlayerShield = null
@export var mesh: MeshInstance3D = null
@export var collider: CollisionShape3D = null
@export var energy_indicator: PlayerEnergyIndicator = null
@export var blast_area: PlayerBlastArea = null
@export var sounds_manager: PlayerSoundsManager = null

var _movement: PlayerMovement = null
var _damage: PlayerDamage = null
var _stretcher: PlayerStretcher = null
var _signals: PlayerSignals = null

var dead = false

func _ready() -> void:
	_signals = PlayerSignals.new()
	
	_spawn_movement_and_connect_signals()
	_stretcher = PlayerStretcher.new(
		self, 
		player_stretch_config
	)
	
	_spawn_damage_and_connect_signals()
	
	force_field.configure(
		self,
		force_field_config
	)
	particle_emitter.configure(
		self,
		particle_emitter_config
	)
	shield.configure(
		_signals,
		player_shield_config
	)
	blast_area.configure(
		self,
		blast_config
	)
	_signals.blast_used = blast_area.blast_used
	_signals.cant_blast = blast_area.cant_blast
	
	sounds_manager.configure(
		self,
		_signals,
		sounds_config
	)
	
	Game.active_level_set.connect(_on_active_level_set)
	
	dead = false

func _spawn_movement_and_connect_signals() -> void:
	_movement = PlayerMovement.new(
		self, 
		movement_config,
	)
	var dash_manager := _movement._dash_manager
	_signals.charge_fraction_updated = dash_manager.charge_fraction_updated
	_signals.player_dashing = dash_manager.player_dashing
	_signals.player_done_dashing = dash_manager.player_done_dashing
	_signals.center_pull_applied = _movement._center_pull_manager.applying_center_pull
	_signals.toggled_charging_dash = _movement._dash_manager.toggled_charging_dash

func _spawn_damage_and_connect_signals() -> void:
	_damage = PlayerDamage.new(
		self, 
		damage_config
	)
	
	var taker := _damage._damage_taker
	_signals.player_took_damage = taker.took_damage
	_signals.player_healed = taker.healed
	_signals.player_killed = taker.killed
	_signals.toggled_damage_taker_active = taker.toggled_active
	_signals.player_grace_period_toggled = _damage._grace_period_maker.grace_period_toggled
	
	_signals.player_killed.connect(_on_player_killed)
	_signals.player_grace_period_toggled.connect(_on_grace_period_toggle)

func _on_active_level_set(level: Level) -> void:
	if level:
		level.environment_set.connect(_on_environment_set)
		level.player_energy_set.connect(_on_energy_manager_set)
		level.set_player(self)

func _on_environment_set(environment: GameplayEnviorment) -> void:
	if environment:
		var flash_on_hit_duration := _damage._config.flasher_config.flash_duration
		var request_environment_flash := func(
			_damage_taken: int,
			_damage_causer: DamageCauser,
			_damage_taker: DamageTaker
		):
			environment.flash_black_and_white(flash_on_hit_duration)
		var toggle_environment_bloom := func(charging: bool):
			if charging and has_dash_velocity():
				environment.toggle_player_focus(true)
			else:
				environment.toggle_player_focus(false)
			
		_signals.player_took_damage.connect(request_environment_flash)
		_signals.toggled_charging_dash.connect(toggle_environment_bloom)
		
func _on_energy_manager_set(energy: PlayerEnergyManager) -> void:
	energy_indicator.configure(self, energy)

func _input(event: InputEvent) -> void:
	if dead or Game._paused or get_viewport().is_input_handled():
		return
		
	_movement.handle_input(event)
	blast_area.handle_input(event)
	
func _process(delta: float) -> void:
	_movement.handle_process(delta)

func _physics_process(delta: float) -> void:
	if dead:
		return
		
	_movement.handle_physics_process(delta)
	blast_area.handle_physics_process(delta)
	
func _on_player_killed(_by: DamageCauser) -> void:
	dead = true 
	mesh.visible = false
	set_collider_enabled.call_deferred(false)
	
func _on_grace_period_toggle(active: bool) -> void:
	set_collider_enabled(!active)
	
func set_collider_enabled(enabled: bool) -> void:
	collider.disabled = !enabled

func damage_taker() -> DamageTaker:
	return _damage._damage_taker

func damage_causer() -> DamageCauser:
	return _damage._damage_causer

func signals() -> PlayerSignals:
	return _signals

func dying_duration() -> float:
	return damage_config.player_death_duration

func has_dash_velocity() -> bool:
	return _movement._dash_manager.has_dash_velocity()

func kill() -> void:
	_damage.kill()
