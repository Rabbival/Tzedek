extends Node3D
class_name ParticlesPostDeathParent

var _effects: Array[GPUParticles3D] = []
var velocity: Vector3 = Vector3.ZERO

func _init(effects: Array[GPUParticles3D]) -> void:
	_effects = effects.duplicate_deep()

	for effect in effects:
		effect.reparent(self)
		effect.finished.connect(_on_effect_finished.bind(effect))
	
func _on_effect_finished(effect: GPUParticles3D) -> void:
	_effects = _effects.filter(
		func(e): return e != effect
	)
	if _effects.is_empty():
		queue_free()
	
func _physics_process(delta: float) -> void:
	position += delta * velocity
