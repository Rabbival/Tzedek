extends Node3D
class_name EnemySpawner

@export var enemies_spawning: Dictionary[EnemyType.Type, int] = {}

func spawn_enemy_of_type(type: EnemyType.Type) -> void:
	var enemy_scene: PackedScene = SceneByKey.enemy_by_type.get(type)
	var enemy = enemy_scene.instantiate()
	if enemy is Enemy:
		enemy._enemy_type = type
#		TODO: use GlobalConsts.ARENA_RADIUS to set its position to being somewhere around the arena circle
#		TODO: think- should I give them initial speed
