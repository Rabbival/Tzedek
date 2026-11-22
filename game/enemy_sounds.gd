extends Node3D
class_name EnemySounds

const Type = EnemyType.Type

@export var aware_sounds: Dictionary[Type, AudioStream] = {}
@export var hurt_sounds: Dictionary[Type, AudioStream] = {}
@export var death_sounds: Dictionary[Type, AudioStream] = {}
