extends CanvasLayer

@export var rect: TransitionerColorRect = null

#DEBUG
var _last_is_to: bool = false

#DEBUG
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("DEBUG"):
		perform_transition(
			!_last_is_to,
			1.0
		)
		_last_is_to = !_last_is_to
		

func perform_transition(
	to_black: bool,
	duration: float
) -> void:
	if to_black:
		rect.fade_to_black(duration)
	else:
		rect.fade_from_black(duration)
