extends WorldEnvironment
class_name GameplayEnviorment

signal flash_black_and_white(duration: float)

var _default_saturation: float = 1.0
var _looks_reverter: Timer = null

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	_default_saturation = environment.adjustment_saturation
	flash_black_and_white.connect(_on_flash_request)
	
	Game.game_about_to_restart.connect(
		_revert_color_to_default
	)

func _on_level_set(level: Level) -> void:
	if level:
		level.set_environment(self)
	
func _on_flash_request(flash_duration: float):
	if _looks_reverter:
		_looks_reverter.queue_free()
		
	environment.adjustment_saturation = 0.0
	
	_looks_reverter = Timer.new()
	add_child(_looks_reverter)
	_looks_reverter.wait_time = flash_duration
	_looks_reverter.set_ignore_time_scale(true)
	_looks_reverter.one_shot = true
	_looks_reverter.start()
	_looks_reverter.timeout.connect(_revert_color_to_default)
	
func _revert_color_to_default() -> void:
	_looks_reverter = null
	environment.adjustment_saturation = _default_saturation
