extends Node3D
class_name EnemyManager

@export var enemy_spawer_config: EnemySpawnerConfig = null
@export var damage_tracker_config: EnemyDamageTrackerConfig = null

var _spawner: EnemySpawner = null
var _damage_tracker: EnemyDamageTracker = null

func _ready() -> void:
	_spawner = EnemySpawner.new(
		self,
		enemy_spawer_config
	)
	_damage_tracker = EnemyDamageTracker.new(
		damage_tracker_config
	)
	
func _process(delta: float) -> void:
	_spawner.handle_process(delta)
	
func _physics_process(delta: float) -> void:
	_damage_tracker.handle_physics_process(delta)
	
func add_new_enemy(enemy: Enemy) -> void:
	add_child(enemy)
	_damage_tracker.connect_to_enemy(enemy.signals())
