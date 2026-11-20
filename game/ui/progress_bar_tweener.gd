class_name ProgressBarTweener

var _progress_bar: TextureProgressBar = null
var _tween_parent_node: Node = null

var _original_color: Color = Color.TRANSPARENT

var _ongoing_value_tween: Tween = null
var _ongoing_color_tween: Tween = null

func _init(
	progress_bar: TextureProgressBar,
	tween_parent_node: Node
) -> void:
	_tween_parent_node = tween_parent_node
	_progress_bar = progress_bar
	
	_original_color = progress_bar.tint_progress

func tween_bar_value(
	new_value: float,
	tween_duration: float
) -> void:
	var current_value := _progress_bar.value
	if current_value == new_value:
		return
		
	if _ongoing_value_tween:
		_ongoing_value_tween.kill()
		
	_ongoing_value_tween = _tween_parent_node.create_tween()
	_ongoing_value_tween.set_ease(Tween.EASE_OUT)
	_ongoing_value_tween.set_trans(Tween.TRANS_CIRC)
	_ongoing_value_tween.tween_method(
		_set_bar_value, 
		current_value, 
		new_value,
		tween_duration
	)
	_ongoing_value_tween.tween_callback(
		func(): _ongoing_value_tween = null
	)
	
func _set_bar_value(value: float) -> void:
	_progress_bar.value = value

func flash_bar_color_then_revert(
	flash_color: Color,
	flash_duration: float
) -> void:
	var current_color := _progress_bar.tint_progress
	if current_color == flash_color:
		return
		
	if _ongoing_color_tween:
		_ongoing_color_tween.kill()
	_progress_bar.tint_progress = flash_color
		
	_ongoing_color_tween = _tween_parent_node.create_tween()
	_ongoing_color_tween.set_ease(Tween.EASE_IN)
	_ongoing_color_tween.set_trans(Tween.TRANS_CIRC)
	_ongoing_color_tween.tween_method(
		_set_bar_color, 
		flash_color, 
		_original_color,
		flash_duration
	)
	_ongoing_color_tween.tween_callback(
		func(): _ongoing_color_tween = null
	)
	
func _set_bar_color(color: Color) -> void:
	_progress_bar.tint_progress = color

func bar_max() -> float:
	return _progress_bar.max_value
