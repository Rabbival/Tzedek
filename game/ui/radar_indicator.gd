extends MeshInstance3D
class_name RadarIndicator

func _ready() -> void:
	visible = true

func set_active(active: bool) -> void:
	visible = active
