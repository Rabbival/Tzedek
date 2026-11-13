extends Resource
class_name EnemySpawnBatch

@export var enemies: Dictionary[EnemyType.Type, int] = {}

func _init(provided_enemies: Dictionary[EnemyType.Type, int] = {}) -> void:
	enemies = provided_enemies
