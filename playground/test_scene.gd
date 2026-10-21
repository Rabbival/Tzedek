extends Node3D

func _ready() -> void:
	Game.active_scene_tree = get_tree()
