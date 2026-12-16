extends Camera3D
class_name GameplayCamera

signal camera_zoom_changed(zoom: float)
signal request_shake(shake_config: ScreenShakeConfig)
signal request_new_target(target: Node3D)

@export var player: Player = null
@export var phantom: PhantomCamera3D = null
@export var max_zoom: float = 180.0
@export var min_dash_to_react: float = 0.4
@export var zoom_out_tween_duration: float = 0.8
@export var zoom_in_tween_duration: float = 1.4

var _ongoing_zoomer: Tween = null
var default_size: float = 1.0

var _ongoing_shake_reducer: Tween = null
var _ongoing_shake: PhantomCameraNoise3D = null

func _ready() -> void:
	Game.set_camera(self)
	default_size = size
	current = true
	
	phantom.noise = null
	
	Game.game_pause_toggled.connect(_on_pause_toggle)
	player.signals().charge_fraction_updated.connect(_on_player_dash_charge)
	player.signals().player_dashing.connect(_on_player_dashing)
	request_shake.connect(_on_shake_request)
	request_new_target.connect(func(target: Node3D): phantom.follow_target = target)

func _on_pause_toggle(paused: bool) -> void:
	if _ongoing_shake_reducer:
		if paused:
			_ongoing_shake_reducer.pause()
		else:
			_ongoing_shake_reducer.play()

func _on_player_dash_charge(charge: float) -> void:
	var normalized_charge := _relevant_charge_normalized(charge)
	if normalized_charge <= 0.0:
		return
	var delta_range := max_zoom - default_size
	var target_zoom := default_size + delta_range * normalized_charge
	_tween_camera_zoom(target_zoom, zoom_out_tween_duration)
	
func _on_player_dashing(charge: float) -> void:
	var normalized_charge = _relevant_charge_normalized(charge)
	if normalized_charge <= 0.0:
		return
		
	if size > default_size:
		_tween_camera_zoom(default_size, zoom_in_tween_duration)
	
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
	_ongoing_zoomer.set_trans(Tween.TRANS_SINE)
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
		
func _on_shake_request(shake_config: ScreenShakeConfig) -> void:
	var shake := PhantomCameraNoise3D.new()
	shake.rotational_noise = false
	shake.positional_noise = true
	shake.amplitude = shake_config.amplitude
	shake.frequency = shake_config.frequency
	_shake_then_calm(shake, shake_config.duration)
	
func _shake_then_calm(
	shake: PhantomCameraNoise3D,
	duration: float
) -> void:
	if _ongoing_shake_reducer:
		_ongoing_shake_reducer.kill()
	_ongoing_shake = shake
	phantom.noise = shake
	
	_ongoing_shake_reducer = create_tween()
	_ongoing_shake_reducer.set_ignore_time_scale(true)
	_ongoing_shake_reducer.set_ease(Tween.EASE_IN)
	_ongoing_shake_reducer.set_trans(Tween.TRANS_SINE)
	_ongoing_shake_reducer.tween_method(
		_set_shake_amplitude,
		shake.amplitude,
		0.0, 
		duration
	)
	_ongoing_shake_reducer.parallel().tween_method(
		_set_shake_frequency, 
		shake.frequency,
		0.0, 
		duration
	)
	_ongoing_shake_reducer.tween_callback(_on_shake_end)
	
func _set_shake_amplitude(amplitude: float) -> void:
	if _ongoing_shake:
		_ongoing_shake.amplitude = amplitude
		phantom.noise = _ongoing_shake
	
func _set_shake_frequency(frequency: float) -> void:
	if _ongoing_shake:
		_ongoing_shake.frequency = frequency
		phantom.noise = _ongoing_shake
	
func _on_shake_end() -> void:
	_ongoing_shake_reducer = null
	_ongoing_shake = null
	phantom.noise = null
