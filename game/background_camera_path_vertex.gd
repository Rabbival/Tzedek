extends Camera3D
class_name BackgroundCameraPathVertex

@export var duration_to_transition_here: float = 2.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	
