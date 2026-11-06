extends CharacterBody3D
class_name Enemy

@export_category("configs")
@export var damage_config: EnemyDamageManagerConfig = null 
@export var shooting_config: EnemyShootingConfig = null
@export var movement_config: EnemyMovementConfig = null

@export_category("nodes")
@export var trigger_collider: TriggerCollider = null
@export var mesh: MeshInstance3D = null
@export var target_tracker: TargetTracker = null
@export var guns: Array[Gun] = []

@export_category("uncategorized configs")
@export var stun_duration_on_hit: float = 1.0

var _damage_manager: EnemyDamageManager = null
var _state_manager: EnemyStateManager = null
var _shooting_manager: EnemyShootingManager = null
var _movement: EnemyMovement = null

func _ready() -> void:
	trigger_collider.area_entered.connect(_on_trigger_area_entered)
	trigger_collider.velocity_application_request.connect(_on_velocity_application_request)

	_state_manager = EnemyStateManager.new(
		target_tracker
	)
	
	_damage_manager = EnemyDamageManager.new(
		self,
		damage_config,
		mesh
	)
	_damage_manager._damage_taker.took_damage.connect(_on_damage_taken)
	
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
		movement_config,
		_shooting_manager
	)

func _physics_process(delta: float) -> void:
	_shooting_manager.handle_physics_process(delta)
	_movement.handle_physics_process(delta)
	move_and_slide()

func _on_trigger_area_entered(area: Area3D) -> void:
	if area is PlayerForceField:
		var player: Player = area.player
		velocity += player.velocity
		_damage_manager._damage_taker.take_damage(player.damage_causer())

func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_state_manager.set_state_for_a_time(
		EnemyStateManager.EnemyState.STUNNED,
		stun_duration_on_hit
	)

func _on_velocity_application_request(velocity_to_apply: Vector3) -> void:
	velocity += velocity_to_apply

func state_is(state: EnemyStateManager.EnemyState) -> bool:
	return _state_manager._current_state == state
