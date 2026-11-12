class_name PlayerPullParticleEmitter

const PULL_STRENGTH_FOR_FULL: float = 100.0

var _effect: GPUParticles3D = null
var _last_applied_speed_pull: Vector2 = Vector2.ZERO

func _init(
	signals: PlayerSignals,
	effect: GPUParticles3D
) -> void:
	_effect = effect
	
	signals.center_pull_applied.connect(_on_center_pull_applied)
	
	effect.emitting = false

func _on_center_pull_applied(pull: Vector2) -> void:
	if pull == _last_applied_speed_pull:
		return
	var was_pulled_before := _last_applied_speed_pull.length() > 0.0
	
		
	if pull.length() > 0.0:
		if not was_pulled_before:
			_effect.emitting = true
#			TODO: use PULL_STRENGTH_FOR_FULL and clamp
		#_effect.amount_ratio = 
	elif was_pulled_before:
		_effect.emitting = false
		
	_last_applied_speed_pull = pull
