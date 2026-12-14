extends CharacterBody3D
class_name Enemy

const ENEMY_SPAWN_DURATION: float = 2.0

@export_group("configs")
@export var damage_config: EnemyDamageManagerConfig = null 
@export var shooting_config: EnemyShootingConfig = null
@export var movement_config: EnemyMovementConfig = null

@export_group("nodes")
@export var trigger_collider: TriggerCollider = null
@export var	main_mesh: MeshInstance3D = null
@export var target_tracker: TargetTracker = null
@export var radar_indicator: RadarIndicator = null
@export var sounds: EnemySounds = null
@export var guns: Array[Gun] = []
@export var meshes_for_hurt_signs: Array[MeshInstance3D] = []

var _damage_manager: EnemyDamageManager = null
var _state_manager: EnemyStateManager = null
var _shooting_manager: EnemyShootingManager = null
var _movement: EnemyMovement = null
var _enemy_type: EnemyType = null
var _signals: EnemySignals = null

var _active: bool = true # to trigger the initial turning-false
	
func configure(type: EnemyType.Type) -> void:
	if meshes_for_hurt_signs.is_empty():
		meshes_for_hurt_signs = [main_mesh]
		
	_signals = EnemySignals.new()
	_signals.tracked_target_changed = target_tracker.tracked_target_changed
	
	trigger_collider.area_entered.connect(_on_trigger_area_entered)
	trigger_collider.velocity_application_request.connect(_on_velocity_application_request)

	_state_manager = EnemyStateManager.new(
		target_tracker, ENEMY_SPAWN_DURATION
	)
	
	_enemy_type = EnemyType.new(type)
	
	set_active.call_deferred(false)
	reset()

func set_active(active: bool) -> void:
	if active == _active:
		return
	
	visible = active
	_active = active
	
	target_tracker.set_active(active)
	trigger_collider.set_active(active)
	radar_indicator.set_active(active)
	
	process_mode = (
		Node.PROCESS_MODE_INHERIT if active
		else Node.PROCESS_MODE_DISABLED
	)
	
	if active:
		reset()
	
func reset() -> void:
	_damage_manager = EnemyDamageManager.new(
		self,
		damage_config,
		meshes_for_hurt_signs
	)
	_signals.took_damage = _damage_manager._damage_taker.took_damage
	_signals.killed = _damage_manager._damage_taker.killed
	
	_shooting_manager = EnemyShootingManager.new(
		self,
		_state_manager, 
		target_tracker,
		shooting_config,
		guns,
		movement_config.rotation_maker_config.time_to_rotate_pi
	)
	_movement = EnemyMovement.new(
		self,
		main_mesh,
		movement_config,
		_shooting_manager,
		_state_manager,
		_damage_manager
	)
	sounds.configure(_signals)
	

func _physics_process(delta: float) -> void:
	if !_active:
		return 
		
	_shooting_manager.handle_physics_process(delta)
	_movement.handle_physics_process(delta)
	move_and_slide()

func _on_trigger_area_entered(area: Area3D) -> void:
	if area is PlayerForceField:
		velocity += area.velocity_to_apply_on_intersection()
		take_damage(area.get_player().damage_causer())
		
func take_damage(from: DamageCauser) -> void:
	_damage_manager._damage_taker.take_damage(from)

func _on_velocity_application_request(velocity_to_apply: Vector3) -> void:
	velocity += velocity_to_apply


func state_is(state: EnemyStateManager.EnemyState) -> bool:
	return _state_manager._current_state == state

func energy_on_death() -> float:
	return _enemy_type.energy_on_death()

func health_on_death() -> int:
	return _enemy_type.health_on_death()

func signals() -> EnemySignals:
	return _signals
	
func get_type() -> EnemyType:
	return _enemy_type
	
func get_active() -> bool:
	return _active
