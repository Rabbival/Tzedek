extends Node

const DEFAULT_TIME_SCALE: float = 1.0
const GAME_FREEZE_TIME_SCALE: float = 0.01

signal time_scale_request(target: float, duration: float)
signal time_freeze_request(duration: float)

var _time_scale_when_ongoing: float = DEFAULT_TIME_SCALE
var _ongoing_time_scaler: Tween = null
var _ongoing_unfreeze_timer: Timer = null

func _ready() -> void:
	Game.game_pause_toggled.connect(_on_pause_toggle)
	time_scale_request.connect(_on_time_scale_request)
	time_freeze_request.connect(_on_time_freeze_request)
	
	_time_scale_when_ongoing = DEFAULT_TIME_SCALE
	
	_ongoing_time_scaler = null
	_ongoing_unfreeze_timer = null
	
func _on_pause_toggle(paused: bool) -> void:
	if paused:
		_pause_time()
	else:
		_unpause_time()

func _pause_time() -> void:
	_set_time_scale(0.0, false)
	if _ongoing_time_scaler:
		_ongoing_time_scaler.pause()
	if _ongoing_unfreeze_timer:
		_ongoing_unfreeze_timer.paused = true
	
func _unpause_time() -> void:
	if _ongoing_time_scaler:
		_ongoing_time_scaler.play()
	if _ongoing_unfreeze_timer:
		_ongoing_unfreeze_timer.paused = false
		_ongoing_unfreeze_timer.start(_ongoing_unfreeze_timer.time_left)
	else:
		_set_time_scale(_time_scale_when_ongoing, false)
			
func _on_time_scale_request(target: float, duration: float) -> void:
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
	
	if Game._paused:
		_ongoing_time_scaler.stop()

func _on_time_scaler_done() -> void:
	_ongoing_time_scaler = null

func _set_scale_when_ongoing(value: float) -> void:
	_time_scale_when_ongoing = value
	_set_time_scale(value, false)

func _on_time_freeze_request(duration: float) -> void:
	if _ongoing_unfreeze_timer:
		_ongoing_unfreeze_timer.queue_free()
	if _ongoing_time_scaler:
		_ongoing_time_scaler.pause()
	
	_ongoing_unfreeze_timer = Timer.new()
	Game.make_child_of_root(_ongoing_unfreeze_timer)
	_ongoing_unfreeze_timer.one_shot = true
	_ongoing_unfreeze_timer.wait_time = duration
	_ongoing_unfreeze_timer.ignore_time_scale = true
	_ongoing_unfreeze_timer.timeout.connect(_unfreeze_game)
	
	if !Game._paused:
		_set_time_scale(GAME_FREEZE_TIME_SCALE, true)
		_ongoing_unfreeze_timer.start()

func _unfreeze_game() -> void:
	if _ongoing_unfreeze_timer:
		_ongoing_unfreeze_timer.queue_free()
		_ongoing_unfreeze_timer = null
	
	if !Game._paused:
		_set_time_scale(_time_scale_when_ongoing, true)
	if _ongoing_time_scaler:
		_ongoing_time_scaler.play()

func _set_time_scale(scale: float, skip_audio: bool) -> void:
	Engine.time_scale = scale
	
	if skip_audio:
		return 
		
	var gameplay_audio: Array[Node] = Game.get_scene_tree().get_nodes_in_group(
		GlobalConsts.GAMEPLAY_AUDIO_GROUP_NAME
	)
	for node in gameplay_audio:
		if node is AudioStreamPlayer3D:
			if scale > 0.0:
				node.stream_paused = false
				node.pitch_scale = scale
			else:
				node.stream_paused = true
