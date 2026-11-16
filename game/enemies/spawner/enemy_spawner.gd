extends Node3D
class_name EnemySpawner

const SPAWN_CIRCLE_DIVISIONS: int = 32


@export var intial_speed_range: FloatRange = null
@export var spawn_distace_from_circle: float = 400.0
@export var batches: Array[EnemySpawnBatch] = []

@export_group("debug")
@export var single_batch_override: EnemySpawnBatch = null

var _her_ship: HerShip = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _available_angle_indexes: Array[int] = []
var _next_batch: EnemySpawnBatch = null
var _batch_spawn_delayer: Timer = null
var _enemies_instantiated: int = 0

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	if single_batch_override:
		batches = [single_batch_override]
	
func _on_level_set(level: Level) -> void:
	if level:
		_her_ship = level.get_her_ship()
		_pop_next_batch()

func _pop_next_batch() -> void:
	_next_batch = batches.pop_front()
	if _next_batch:	
		spawn_enemy_batch(_next_batch)
		
		_batch_spawn_delayer = Timer.new()
		_batch_spawn_delayer.wait_time = _next_batch.delay_until_next_one
		_batch_spawn_delayer.timeout.connect(_pop_next_batch)
		self.add_child(_batch_spawn_delayer)
		_batch_spawn_delayer.start()

func spawn_enemy_batch(batch: EnemySpawnBatch) -> void:
	_reset_choice_angles()
	for enemy_type in batch.enemies:
		var enemy_count = batch.enemies[enemy_type]
		for _index in range(0, enemy_count):
			_spawn_enemy_of_type(enemy_type)

func _spawn_enemy_of_type(type: EnemyType.Type) -> void:
	var enemy_scene: PackedScene = SceneByKey.enemy_by_type.get(type)
	var enemy = enemy_scene.instantiate()
	_enemies_instantiated += 1
	if enemy is Enemy:
		_configure_new_enemy(enemy, type)
		
func _configure_new_enemy(enemy: Enemy, type: EnemyType.Type) -> void:
	self.add_child(enemy)
	enemy.configure(type)
	enemy.position = _randomize_new_enemy_position()
	enemy.name = "Enemy" + str(_enemies_instantiated)
	var speed_size := intial_speed_range.random(_rng)
	enemy.velocity = speed_size * (
			_her_ship.position - enemy.position
		)

func _randomize_new_enemy_position() -> Vector3:
	var angle_index := _choose_random_angle_and_remove()
	var angle := angle_index * (2 * PI) / SPAWN_CIRCLE_DIVISIONS 
	var offset_vector := Vector3(
		0.0, 
		GlobalConsts.ARENA_RADIUS + spawn_distace_from_circle, 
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
	for index in range(0, SPAWN_CIRCLE_DIVISIONS):
		_available_angle_indexes.push_back(index)
