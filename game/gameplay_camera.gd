extends Camera3D
class_name GameplayCamera

signal camera_zoom_changed(zoom: float)

@export var player: Player = null
@export var max_zoom: float = 180.0
@export var min_dash_to_react: float = 0.5
@export var zoom_out_tween_duration: float = 0.8
@export var zoom_in_tween_duration: float = 1.4

var _ongoing_zoomer: Tween = null
var default_size: float = 1.0

func _ready() -> void:
	Game.set_camera(self)
	default_size = size
	
	player.signals().charge_fraction_updated.connect(_on_player_dash_charge)
	player.signals().player_dashing.connect(_on_player_dashing)

func _on_player_dash_charge(charge: float) -> void:
	var normalized_charge := _relevant_charge_normalized(charge)
	if normalized_charge <= 0.0:
		return
	var delta_range := max_zoom - default_size
	var target_zoom := default_size + delta_range * normalized_charge
	_tween_camera_zoom(target_zoom, zoom_out_tween_duration)
	
func _on_player_dashing(charge: float) -> void:
	if size > default_size:
		_tween_camera_zoom(default_size, zoom_in_tween_duration)
	
	var normalized_charge = _relevant_charge_normalized(charge)
	if normalized_charge <= 0.0:
		return
	
	
func _relevant_charge_normalized(charge: float) -> float:
	if min_dash_to_react < 1.0 and min_dash_to_react >= 0.0:
		var relevant_charge = charge - min_dash_to_react
		if relevant_charge > 0.0:
			return relevant_charge / (1.0 - min_dash_to_react)
	return 0.0

func _tween_camera_zoom(
	target_zoom: float,
	duration: float
) -> void:
	if _ongoing_zoomer:
		_ongoing_zoomer.kill()
		
	_ongoing_zoomer = create_tween()
	_ongoing_zoomer.set_ease(Tween.EASE_OUT)
	_ongoing_zoomer.tween_method(
		_set_camera_zoom,
		size,
		target_zoom,
		duration
	)
	_ongoing_zoomer.tween_callback(_free_ongoing_zoom)
	
func _set_camera_zoom(value: float) -> void:
	size = value
	camera_zoom_changed.emit(size)
		
func _free_ongoing_zoom() -> void:
	_ongoing_zoomer = null
		
