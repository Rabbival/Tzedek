extends Node3D
class_name TestScene

func _ready() -> void:
	Game.set_scene_tree(get_tree())
