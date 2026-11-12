class_name EnemyDamageManager

#Change to be by-enemy when there will be enemy types?
const ENERGY_TO_ADD_ON_ENEMY_DEATH: float  = 20.0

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
	_damage_taker.took_damage.connect(_on_damage_taken)
	
	_damage_visualizer = EnemyDamageVisualizer.new(
		mesh, 
		_damage_taker, 
		config.damage_visualizer_config
	)
	
func _on_damage_taken(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_enemy._state_manager.set_state_for_a_time(
		EnemyStateManager.EnemyState.STUNNED,
		_config.enemy_stun_duration
	)

func _on_death(by: DamageCauser) -> void:
	_enemy.trigger_collider.queue_free()
	_give_player_more_energy(by)
	await Game.get_scene_tree().create_timer(
		_config.damage_visualizer_config.damage_taken_flash_duration
	).timeout
	_damage_visualizer._disconnect_effects_with_velocity(
		_enemy.velocity
	)
	_enemy.queue_free()

func _give_player_more_energy(killer: DamageCauser) -> void:
	Game.get_level().get_player_energy().add_energy(ENERGY_TO_ADD_ON_ENEMY_DEATH)
	var debris_instance := _damage_visualizer.create_death_energy_instance()
	debris_instance.emitting = true
	debris_instance.finished.connect(func(): debris_instance.queue_free())
	killer.get_owner().add_child(debris_instance)
	
