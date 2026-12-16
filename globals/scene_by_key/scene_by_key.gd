extends Node

@export var enemy_by_type: Dictionary[EnemyType.Type, PackedScene] = {}
@export var bullet_by_type: Dictionary[BulletType.Type, PackedScene] = {}
@export var level_by_id: Dictionary[LevelId.Id, PackedScene] = {}
