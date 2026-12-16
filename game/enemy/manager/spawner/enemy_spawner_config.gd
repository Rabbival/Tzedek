extends Resource
class_name EnemySpawnerConfig

@export var spawn_circle_divisions: int = 32
@export var intial_speed_range: FloatRange = null
@export var spawn_distace_from_circle: float = 300.0
@export var batches: Array[EnemySpawnBatch] = []

@export_group("debug")
@export var single_batch_override: EnemySpawnBatch = null

func _init(
	provided_spawn_circle_divisions: int = 32,
	provided_intial_speed_range: FloatRange = null,
	provided_spawn_distace_from_circle: float = 300.0,
	provided_batches: Array[EnemySpawnBatch] = []
) -> void:
	spawn_circle_divisions = provided_spawn_circle_divisions
	intial_speed_range = provided_intial_speed_range
	spawn_distace_from_circle = provided_spawn_distace_from_circle
	batches = provided_batches

func max_of_enemy_for_all_batches() -> Dictionary[EnemyType.Type, int]:
	var maxes := {}
	for type in EnemyType.Type.values():
		maxes[type] = 0
	for batch in batches:
		for enemy_type in batch.enemies:
			var enemy_count_for_batch = batch.enemies[enemy_type]
			if !enemy_count_for_batch:
				continue
			if enemy_count_for_batch > maxes[enemy_type]:
				maxes[enemy_type] = enemy_count_for_batch
	return maxes
