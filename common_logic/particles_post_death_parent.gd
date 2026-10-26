extends CharacterBody3D
class_name ParticlesPostDeathParent

var _effects: Array[GPUParticles3D] = []

func _init(effects: Array[GPUParticles3D]) -> void:
	_effects = effects
	
	for effect in effects:
		effect.reparent(self)
		effect.finished.connect(_make_effect_finished_callback(effect))
	
func _make_effect_finished_callback(effect: GPUParticles3D) -> Callable:
	return func():
		_effects = _effects.filter(
			func(e): return e != effect
		)
		if _effects.is_empty():
			queue_free()
	
func _physics_process(_delta: float) -> void:
	move_and_slide()
