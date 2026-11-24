extends ColorRect
class_name TransitionerColorRect

const PROGRESS_NAME: String = "factor"

var _shader: ShaderMaterial = null
var _ongoing_transition: Tween = null

func _ready() -> void:
	if material is ShaderMaterial:
		_shader = material
		
func fade_to_black(duration: float) -> Tween:
	return _perform_transition(1.0, duration)
	
func fade_from_black(duration: float) -> Tween:
	return _perform_transition(0.0, duration)
	
func _perform_transition(target: float, duration: float) -> Tween:
	if _ongoing_transition:
		_ongoing_transition.kill()
		
	_ongoing_transition = create_tween()
	_ongoing_transition.set_ignore_time_scale(true)
	_ongoing_transition.tween_method(
		_set_progress, 
		_shader.get_shader_parameter(PROGRESS_NAME),
		target,
		duration
	)
	_ongoing_transition.tween_callback(func(): _ongoing_transition = null)
	return _ongoing_transition
	
func _set_progress(value: float) -> void:
	_shader.set_shader_parameter(PROGRESS_NAME, value)
	
