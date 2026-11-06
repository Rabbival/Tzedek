class_name EnemyDamageManager

var _enemy: Enemy = null
var _config: EnemyDamageManagerConfig = null
var _damage_taker: DamageTaker = null
var _damage_visualizer: EnemyDamageVisualizer = null

func _init(
	enemy: Enemy,
	config: EnemyDamageManagerConfig,
	mesh: MeshInstance3D
) -> void:
	_enemy = enemy
	_config = config
	
	_damage_taker = DamageTaker.from_config(
		config.damage_taker_config
	)
	_damage_taker.killed.connect(_on_death)
	
	
	_damage_visualizer = EnemyDamageVisualizer.new(
		mesh, 
		_damage_taker, 
		config.damage_visualizer_config
	)
	

func _on_death(_by: DamageCauser) -> void:
	_enemy.trigger_collider.queue_free()
	await Game.get_scene_tree().create_timer(
		_config.damage_visualizer_config.damage_taken_flash_duration
	).timeout
	_damage_visualizer._disconnect_effects_with_velocity(
		_enemy.velocity
	)
	_enemy.queue_free()
