extends MeshInstance3D
class_name Gun

const EnemyState = EnemyStateManager.EnemyState

var _config: EnemyShootingConfig = null
var _enemy: Enemy = null
var _target_tracker: TargetTracker = null

var _shooting_readiness: float = 0.0
var _shooting_readiness_tween: Tween = null

func _ready() -> void:
	_shooting_readiness = 0.0
	
func configure(
	enemy: Enemy,
	target_tracker: TargetTracker,
	config: EnemyShootingConfig,
) -> void:
	_enemy = enemy
	_config = config
	_target_tracker = target_tracker

func fire_shooting_readiness_tween(warm_up: bool) -> void:
	if _shooting_readiness_tween:
		_shooting_readiness_tween.kill()
		
	var target = 0.0
	if warm_up:
		target = 1.0	
			
	var delta_to_target = absf(target - _shooting_readiness)
	if delta_to_target <= 0.0:
		return
	
	var change_duration = delta_to_target * _config.shot_charge_duration
	
	_shooting_readiness_tween = Game.get_scene_tree().create_tween()
	_shooting_readiness_tween.tween_method(
		_set_readiness_value, 
		_shooting_readiness, 
		target, 
		change_duration
	)
	_shooting_readiness_tween.tween_callback(_on_readiness_tween_end)
	
func _set_readiness_value(value: float) -> void:
	_shooting_readiness = value
	
func _on_readiness_tween_end() -> void:
	_shooting_readiness_tween = null
	
func shoot_and_reload() -> void:
	_shooting_readiness = 0.0
	fire_shooting_readiness_tween(true)
	
	var shot_direction = transform.basis.y
	_spawn_bullet(shot_direction)

func _spawn_bullet(shot_direction: Vector3) -> void:
	var bullet := _config.bullet_scene.instantiate()
	if bullet is Bullet:
		bullet.position = global_position
		var angle_from_y = Vector3.UP.signed_angle_to(shot_direction, Vector3.BACK)
		bullet.rotate_z(angle_from_y)
		Game.get_level().add_child(bullet)
