extends WorldEnvironment
class_name GameplayEnviorment

var _freeze_time_on_player_hit: float = 0.0

var _default_saturation: float = 1.0
var _looks_reverter: Timer = null

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)
	_default_saturation = environment.adjustment_saturation

func _on_level_set(level: Level) -> void:
	if level:
		level.player_set.connect(_on_player_set)
		if level.get_player():
			_on_player_set(level.get_player())
	
func _on_player_set(player: Player) -> void:
	if player:
		player.signals().player_took_damage.connect(_on_player_took_damage)
		_freeze_time_on_player_hit = player.damage_config.time_freeze_on_player_taking_hit
	
func _on_player_took_damage(
	_damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
):
	if _looks_reverter:
		_looks_reverter.queue_free()
		
	environment.adjustment_saturation = 0.0
	
	_looks_reverter = Timer.new()
	add_child(_looks_reverter)
	_looks_reverter.wait_time = _freeze_time_on_player_hit
	_looks_reverter.set_ignore_time_scale(true)
	_looks_reverter.one_shot = true
	_looks_reverter.start()
	_looks_reverter.timeout.connect(_revert_color_to_default)
	
func _revert_color_to_default() -> void:
	_looks_reverter = null
	environment.adjustment_saturation = _default_saturation
