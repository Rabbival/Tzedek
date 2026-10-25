extends Node

const DEFAULT_TIME_SCALE: float = 1.0

var time_scale_when_ongoing: float = DEFAULT_TIME_SCALE

func _ready() -> void:
	Game.game_pause_toggled.connect(_on_pause_toggle)
	
	time_scale_when_ongoing = DEFAULT_TIME_SCALE
	
func _on_pause_toggle(paused: bool) -> void:
	if paused:
		Engine.time_scale = 0.0
	else:
		Engine.time_scale = time_scale_when_ongoing
