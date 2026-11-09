class_name ProgressBarTweener

var _progress_bar: TextureProgressBar = null
var _tween_parent_node: Node3D = null

var _ongoing_tween: Tween = null

func _init(
	progress_bar: TextureProgressBar,
	tween_parent_node: Node3D
) -> void:
	_tween_parent_node = tween_parent_node
	_progress_bar = progress_bar

func tween_bar_value(
	new_value: float,
	tween_duration: float
) -> void:
	if _ongoing_tween:
		_ongoing_tween.kill()
		
	_ongoing_tween = _tween_parent_node.create_tween()
	_ongoing_tween.tween_method(
		_set_bar_value, 
		_progress_bar.value, 
		new_value,
		tween_duration
	)
	_ongoing_tween.tween_callback(func(): _ongoing_tween = null)
	
func _set_bar_value(value: float) -> void:
	_progress_bar.value = value
