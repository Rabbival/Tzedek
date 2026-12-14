extends Resource
class_name EnemySpawnBatch

@export var enemies: Dictionary[EnemyType.Type, int] = {}
@export var delay_until_next_one: float = 12.0
@export var progress_camera_on_spawn: bool = false

func _init(
	provided_enemies: Dictionary[EnemyType.Type, int] = {},
	provided_delay_until_next_one: float = 12.0,
	provided_progress_camera_on_spawn: bool = false
) -> void:
	enemies = provided_enemies
	delay_until_next_one = provided_delay_until_next_one
	progress_camera_on_spawn = provided_progress_camera_on_spawn
