extends Node

@export var enemy_by_type: Dictionary[EnemyType.Type, PackedScene] = {}

func get_enemy(type: EnemyType.Type) -> PackedScene:
	return enemy_by_type[type]
