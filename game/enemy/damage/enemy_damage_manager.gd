class_name EnemyDamageManager

var _enemy: Enemy = null
var _config: EnemyDamageManagerConfig = null
var _damage_taker: DamageTaker = null
var _damage_visualizers: Array[EnemyDamageVisualizer] = []

var _enemy_death_delay_timer: Timer = null

func _init(
	enemy: Enemy,
	config: EnemyDamageManagerConfig,
	meshes_for_hurt_signs: Array[MeshInstance3D],
) -> void:
	_enemy = enemy
	_config = config
	
	_damage_taker = DamageTaker.from_config(
		config.damage_taker_config,
		_enemy
	)
	_damage_taker.killed.connect(_on_death)
	_damage_taker.took_damage.connect(_on_damage_taken)
	
	for mesh in meshes_for_hurt_signs:
		_damage_visualizers.push_back(EnemyDamageVisualizer.new(
			mesh, 
			_damage_taker, 
			config.damage_visualizer_config
		))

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
	if _enemy_death_delay_timer:
		return 
		
	_damage_taker.took_damage.disconnect(_on_damage_taken)
		
	GlobalSignals.an_enemy_died.emit(_enemy)
	for visualizer in _damage_visualizers:
		_visualize_ship_health_collection(visualizer)
		_visualize_player_energy_collection(by, visualizer)
	
	_enemy_death_delay_timer = Timer.new()
	_enemy_death_delay_timer.wait_time = _config.damage_visualizer_config.damage_taken_flash_duration
	_enemy.add_child(_enemy_death_delay_timer)
	_enemy_death_delay_timer.start()
	_enemy_death_delay_timer.timeout.connect(_on_enemy_death_completed)
	
	_enemy.trigger_collider.set_active.call_deferred(false)
	
func _on_enemy_death_completed() -> void:
	for visualizer in _damage_visualizers:
		visualizer._disconnect_effects_with_velocity(
			_enemy.velocity
		)
	_enemy.set_active.call_deferred(false)
	GlobalSignals.an_enemy_finished_dying.emit(_enemy)

func _visualize_ship_health_collection(visualizer: EnemyDamageVisualizer) -> void:
	var parent = DeathEnergyParent.new(
		_enemy.position,
		visualizer.death_energy_duration()
	)
	Game.get_level().add_child(parent)
	var debris_instance := visualizer.create_death_energy_instance(true)
	debris_instance.emitting = true
	debris_instance.finished.connect(func(): parent.queue_free())
	parent.add_child(debris_instance)
	
func _visualize_player_energy_collection(
	killer: DamageCauser,
	visualizer: EnemyDamageVisualizer
) -> void:
	var debris_instance := visualizer.create_death_energy_instance(false)
	debris_instance.emitting = true
	debris_instance.finished.connect(func(): debris_instance.queue_free())
	killer.get_owner().add_child(debris_instance)
	
