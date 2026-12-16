class_name EnemySpawner

const ACCOUNTING_FOR_SAMPING_POWER: int = 9
const TIMER_LOOP_DURATION: float = 1.0

signal enemy_waves_done
signal background_progress_requested
signal ticked_seconds_until_next_wave(seconds_left: int)

var _enemy_manager: EnemyManager = null
var _config: EnemySpawnerConfig = null
var _her_ship: HerShip = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _available_angle_indexes: Array[int] = []
var _next_batch: EnemySpawnBatch = null
var _batch_spawn_delayer: CounterLoopsTimer = null
var _inactive_enemies_by_type: Dictionary[EnemyType.Type, EnemyArray] = {}
var _enemy_activation_queue: Array[EnemyType] = []
	
func _init(
	enemy_manager: EnemyManager,
	config: EnemySpawnerConfig
) -> void:
	_enemy_manager = enemy_manager
	_config = config
	_enemy_activation_queue = []
	
	if _config.single_batch_override:
		_config.batches = [_config.single_batch_override]
		
	Game.active_level_set.connect(_on_level_set)
	GlobalSignals.an_enemy_died.connect(_add_enemy_to_inactives_on_death)
	
func _on_level_set(level: Level) -> void:
	if level:
		_her_ship = level.get_her_ship()
		
		var initial_spawn_delayer := CounterLoopsTimer.new(
			TIMER_LOOP_DURATION, 
			int(floorf(Game.fade_in_duration_on_game_start))
		)
		_enemy_manager.add_child(initial_spawn_delayer)
		initial_spawn_delayer.start()
		initial_spawn_delayer.loop_finished.connect(_on_countdown_second_passed)
		initial_spawn_delayer.finished.connect(func():
			_on_countdown_second_passed(0)
			initial_spawn_delayer.queue_free()
			_pop_next_batch()
		)
		
		_initialize_inactive_enemies_store()
		
func _initialize_inactive_enemies_store() -> void:
	var max_count_by_type = {}
	max_count_by_type.assign(_config.max_of_enemy_for_all_batches())
	for type in max_count_by_type:
		var inactive_array: Array[Enemy] = []
		for _index in range(max_count_by_type[type]):
			inactive_array.push_front(_spawn_inactive_enemy(type))
		_inactive_enemies_by_type[type] = EnemyArray.new(inactive_array)

func _spawn_inactive_enemy(type: EnemyType.Type) -> Enemy:
	var enemy_scene: PackedScene = SceneByKey.enemy_by_type.get(type)
	var enemy: Enemy = enemy_scene.instantiate()
	assert(enemy)
	enemy.configure(type)
	enemy.name = str(EnemyType.Type.keys()[type]) + " enemy "
	_enemy_manager.add_new_enemy(enemy)
	return enemy
	
func _add_enemy_to_inactives_on_death(enemy: Enemy) -> void:
	var enemy_type = enemy.get_type().get_type()
	_inactive_enemies_by_type[enemy_type].array.push_front(enemy)

func _pop_next_batch() -> void:
	if _batch_spawn_delayer:
		_batch_spawn_delayer.queue_free()
	
	_next_batch = _config.batches.pop_front()
	if _config.batches.is_empty():
		enemy_waves_done.emit()
		
	if _next_batch:	
		spawn_enemy_batch(_next_batch)

		_batch_spawn_delayer = CounterLoopsTimer.new(
			TIMER_LOOP_DURATION, 
			int(floorf(_next_batch.delay_until_next_one))
		)
		_enemy_manager.add_child(_batch_spawn_delayer)
		_batch_spawn_delayer.start()
		_batch_spawn_delayer.loop_finished.connect(_on_countdown_second_passed)
		_batch_spawn_delayer.finished.connect(func():
			_on_countdown_second_passed(0)
			_pop_next_batch()
		)
		

func spawn_enemy_batch(batch: EnemySpawnBatch) -> void:
	_reset_choice_angles()
	if batch.progress_camera_on_spawn:
		background_progress_requested.emit()
		
	for enemy_type in batch.enemies:
		var enemy_count = batch.enemies[enemy_type]
		var enemies_to_birth: Array = []
		enemies_to_birth.resize(enemy_count)
		enemies_to_birth.fill(EnemyType.new(enemy_type))
		_enemy_activation_queue.append_array(enemies_to_birth)
		
func handle_process(_delta: float) -> void:
	var next_enemy_to_spawn: EnemyType = _enemy_activation_queue.pop_front()
	if next_enemy_to_spawn:
		_activate_an_enemy(next_enemy_to_spawn.get_type())
	
func _activate_an_enemy(type: EnemyType.Type) -> void:
	var array_of_type = _inactive_enemies_by_type[type].array
	var enemy = array_of_type.pop_front()
	if !enemy:
		enemy = _spawn_inactive_enemy(type)
	enemy.set_active.call_deferred(true)
	_randomize_position_and_speed(enemy)
		
func _randomize_position_and_speed(enemy: Enemy) -> void:
	enemy.position = _randomize_new_enemy_position()
	var accounting_for_damping := pow(
		enemy.movement_config.velocity_damp_factor, 
		ACCOUNTING_FOR_SAMPING_POWER
	)
	var speed_size := (
		_config.intial_speed_range.random(_rng) / 
		accounting_for_damping
	)
	enemy.velocity = speed_size * (
		(_her_ship.position - enemy.position).normalized()
	)

func _randomize_new_enemy_position() -> Vector3:
	var angle_index := _choose_random_angle_and_remove()
	var angle := angle_index * (2 * PI) / _config.spawn_circle_divisions 
	var offset_vector := Vector3(
		0.0, 
		GlobalConsts.ARENA_RADIUS + _config.spawn_distace_from_circle, 
		0.0
	)
	var rotated_offset := offset_vector.rotated(Vector3.BACK, angle)
	return _her_ship.position + rotated_offset

func _choose_random_angle_and_remove() -> int:
	var available_index_count := _available_angle_indexes.size()
	if available_index_count > 0:
		var random_index := _rng.randi_range(0, available_index_count - 1)
		return _available_angle_indexes.pop_at(random_index)
	else:
		return 0

func _reset_choice_angles() -> void:
	_available_angle_indexes = []
	for index in range(0, _config.spawn_circle_divisions):
		_available_angle_indexes.push_back(index)

func all_enemies_are_dead() -> bool:
	for child in _enemy_manager.get_children():
		if child is Enemy:
			if child.get_active():
				return false
	return true

func _on_countdown_second_passed(seconds_left: int) -> void:
	if _config.batches.is_empty():
		return
	if _config.batches.get(0).enemies.is_empty():
		return
		
	ticked_seconds_until_next_wave.emit(seconds_left)
	
