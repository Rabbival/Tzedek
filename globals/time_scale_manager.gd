extends Node

const DEFAULT_TIME_SCALE: float = 1.0

signal time_scale_request(target: float, duration: float)
signal time_freeze_request(duration: float)

var _time_scale_when_ongoing: float = DEFAULT_TIME_SCALE
var _ongoing_time_scaler: Tween = null
var _ongoing_time_freeze_timer: Timer = null

func _ready() -> void:
	Game.game_pause_toggled.connect(_on_pause_toggle)
	time_scale_request.connect(_on_time_scale_request)
	time_freeze_request.connect(_on_time_freeze_request)
	
	_time_scale_when_ongoing = DEFAULT_TIME_SCALE
	
	_ongoing_time_scaler = null
	_ongoing_time_freeze_timer = null
	
func _on_pause_toggle(paused: bool) -> void:
	if paused:
		Engine.time_scale = 0.0
		if _ongoing_time_scaler:
			_ongoing_time_scaler.pause()
	else:
		Engine.time_scale = _time_scale_when_ongoing
		if _ongoing_time_scaler:
			_ongoing_time_scaler.play()

func _on_time_scale_request(target: float, duration: float) -> void:
	if Game._paused:
		return
	
	if _ongoing_time_scaler:
		_ongoing_time_scaler.kill()
	
	_ongoing_time_scaler = Game.get_scene_tree().create_tween()
	_ongoing_time_scaler.set_ignore_time_scale(true)
	_ongoing_time_scaler.tween_method(
		_set_scale_when_ongoing, 
		_time_scale_when_ongoing, 
		clampf(target, 0.0, 1.0),
		duration
	)
	_ongoing_time_scaler.tween_callback(_on_time_scaler_done)

func _on_time_scaler_done() -> void:
	_ongoing_time_scaler = null

func _set_scale_when_ongoing(value: float) -> void:
	_time_scale_when_ongoing = value
	Engine.time_scale = value

func _on_time_freeze_request(duration: float) -> void:
	if _ongoing_time_scaler:
		_ongoing_time_scaler.pause()
		
#	TODO:
#	freezing: set scale to 0, make unfreeze timer (ignore time scale, but if paused pause self)
#	unfreezing: set scale to scale_when_ongoing, continue ongoing time scaler if exists, clean unfreeze timer
#	add to pasuing: pause freeze timer if exists
#	add to unpasuing: continue freeze timer if exists
		
#		HOW TO TIMER
	#_flash_canceler = Timer.new()
	#Game.make_child_of_root(_flash_canceler)
	#_flash_canceler.wait_time = flash_duration
	#_flash_canceler.start()
	#_flash_canceler.timeout.connect(_cancel_material_override)
