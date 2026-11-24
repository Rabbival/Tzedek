extends CanvasLayer

@export var rect: TransitionerColorRect = null

func perform_transition(
	to_black: bool,
	duration: float
) -> Tween:
	var tween := (
		rect.fade_to_black(duration) if to_black
		else rect.fade_from_black(duration)
	)
	return tween
