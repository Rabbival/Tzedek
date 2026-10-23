extends Node3D
class_name TestScene

func _ready() -> void:
	Game.set_scene_tree(get_tree())

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("RESTART"):
		get_tree().reload_current_scene()
