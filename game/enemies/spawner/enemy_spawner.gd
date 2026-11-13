extends Node3D
class_name EnemySpawner

const SPAWN_DISTANCE_FROM_SHIP: float = GlobalConsts.ARENA_RADIUS + 30.0
const SPAWN_CIRCLE_DIVISIONS: int = 32

@export var debug_batch: EnemySpawnBatch = null

var _her_ship: HerShip = null
var _particle_effects: EnemyParticleEffects = null
var _rng = RandomNumberGenerator.new()

var _available_angle_indexes: Array[int] = []

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	
func _on_level_set(level: Level) -> void:
	if level:
		_her_ship = level.get_her_ship()
		_particle_effects = level.enemy_particles
		
#		DEBUG
		spawn_enemy_batch(debug_batch)

func spawn_enemy_batch(batch: EnemySpawnBatch) -> void:
	_reset_choice_angles()
	for enemy_type in batch.enemies:
		var enemy_count = batch.enemies[enemy_type]
		for _index in range(0, enemy_count):
			_spawn_enemy_of_type(enemy_type)

func _spawn_enemy_of_type(type: EnemyType.Type) -> void:
	var enemy_scene: PackedScene = SceneByKey.enemy_by_type.get(type)
	var enemy = enemy_scene.instantiate()
	if enemy is Enemy:
		self.add_child(enemy)
		enemy.configure(type, _particle_effects)
		enemy.position = _randomize_new_enemy_position()

#		TODO: give them initial speed towards center

func _randomize_new_enemy_position() -> Vector3:
	var angle_index := _choose_random_angle_and_remove()
	var angle := angle_index * (2 * PI) / SPAWN_CIRCLE_DIVISIONS 
	var offset_vector := Vector3(0.0, SPAWN_DISTANCE_FROM_SHIP, 0.0)
	var rotated_offset := offset_vector.rotated(Vector3.BACK, angle)
	return _her_ship.position + rotated_offset

func _choose_random_angle_and_remove() -> int:
	var available_index_count := _available_angle_indexes.size()
	if available_index_count > 0:
		var random_index := _rng.randi_range(0, available_index_count)
		return _available_angle_indexes.pop_at(random_index)
	else:
		return 0

func _reset_choice_angles() -> void:
	_available_angle_indexes = []
	for index in range(0, SPAWN_CIRCLE_DIVISIONS):
		_available_angle_indexes.push_back(index)
