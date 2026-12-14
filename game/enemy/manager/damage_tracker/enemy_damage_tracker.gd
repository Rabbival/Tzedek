class_name EnemyDamageTracker

var _config: EnemyDamageTrackerConfig = null
var _camera: GameplayCamera = null

var _enemy_damage_taken_this_update: int = 0

func _init(
	config: EnemyDamageTrackerConfig,
) -> void:
	_config = config
	
	var existing_game_camera = Game.get_camera_without_error_on_null()
	if existing_game_camera:
		_camera = existing_game_camera
	else:
		Game.game_camera_set.connect(_on_camera_set)
	
func _on_camera_set(camera: Camera3D) -> void:
	if camera is GameplayCamera:
		_camera = camera
		
func connect_to_enemy(
	enemy_signals: EnemySignals
) -> void:
	enemy_signals.took_damage.connect(_on_enemy_took_damage)

func _on_enemy_took_damage(
	damage_taken: int, 
	_from: DamageCauser, 
	_to: DamageTaker,
) -> void:
	_enemy_damage_taken_this_update += damage_taken

func handle_physics_process(_delta: float) -> void:
	var progress_in_shake_values := _config.damage_taken_responded_with_screen_shake.progress(
		_enemy_damage_taken_this_update
	)
	if progress_in_shake_values > 0.0:
		_camera.request_shake.emit(
			_config.max_shake.reduced_by_factor(progress_in_shake_values)
		)
	_enemy_damage_taken_this_update = 0
	
