extends Camera3D
class_name MainCamera

func _ready() -> void:
	Game.set_camera(self)
