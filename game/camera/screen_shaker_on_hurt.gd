class_name ScreenShakerOnHurt

var _camera: GameplayCamera = null

var _max_shake: ScreenShakeConfig = null
var _max_health_factor: float = 1.0

func _init(
	subscribe_to: DamageTaker,
	max_shake: ScreenShakeConfig,
	max_health_factor: float,
) -> void:
	_max_health_factor = max_health_factor
	_max_shake = max_shake
	
	subscribe_to.took_damage.connect(_on_damage_taken)
	
	var existing_game_camera = Game.get_camera_without_error_on_null()
	if existing_game_camera:
		_camera = existing_game_camera
	else:
		Game.game_camera_set.connect(_on_camera_set)
	
func _on_camera_set(camera: Camera3D) -> void:
	if camera is GameplayCamera:
		_camera = camera
	
func _on_damage_taken(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	if !_camera:
		return
		
	var factored_max_health := float(to._max_health) * _max_health_factor
	var percentage := minf(float(damage_taken) / factored_max_health, 1.0)
	var factored_shake := _max_shake.reduced_by_factor(percentage)
	_camera.request_shake.emit(factored_shake)
