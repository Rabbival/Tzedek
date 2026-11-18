extends Resource
class_name EnemySpawnerConfig

@export var spawn_circle_divisions: int = 32
@export var intial_speed_range: FloatRange = null
@export var spawn_distace_from_circle: float = 400.0
@export var batches: Array[EnemySpawnBatch] = []

@export_group("debug")
@export var single_batch_override: EnemySpawnBatch = null

func _init(
	provided_spawn_circle_divisions: int = 32,
	provided_intial_speed_range: FloatRange = null,
	provided_spawn_distace_from_circle: float = 400.0,
	provided_batches: Array[EnemySpawnBatch] = []
) -> void:
	spawn_circle_divisions = provided_spawn_circle_divisions
	intial_speed_range = provided_intial_speed_range
	spawn_distace_from_circle = provided_spawn_distace_from_circle
	batches = provided_batches
