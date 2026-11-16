extends Camera3D
class_name RadarCamera

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	
func _on_level_set(level: Level) -> void:
	if level:
		var ship_position := level.get_her_ship().position
		position.x = ship_position.x
		position.y = ship_position.y
