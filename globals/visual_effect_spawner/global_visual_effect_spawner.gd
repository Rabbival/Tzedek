extends Node3D

@export var damage_impact: AnimatedSprite3D = null

var time_neutral_effects: Array[AnimatedSprite3D] = []

func _ready() -> void:
	damage_impact.visible = false
	
	GlobalSignals.a_damage_taker_took_damage.connect(_on_damage_taker_damaged)
	TimeScaleManager.time_scale_set.connect(_on_time_scale_set)

func _on_damage_taker_damaged(damaged: DamageTaker, by: DamageCauser) -> void:
	var causer_owner := by.get_owner()
	var taker_owner := damaged.get_owner()
	var position_delta := causer_owner.global_position - taker_owner.global_position
	var effect_position := taker_owner.global_position + 0.5 * position_delta
	
	var impact_animator := damage_impact.duplicate()
	_start_animator(impact_animator, true)
	impact_animator.position = effect_position
	impact_animator.rotation = causer_owner.global_rotation
	
func _start_animator(animator: AnimatedSprite3D, time_neutral: bool) -> void:
	self.add_child(animator)
	animator.visible = true
	animator.play()
	animator.animation_finished.connect(_on_animator_done.bind(animator, time_neutral))
	
	if time_neutral:
		time_neutral_effects.push_back(animator)
		if Engine.time_scale > 0.0:
			animator.speed_scale = 1.0 / Engine.time_scale
	
func _on_animator_done(animator: AnimatedSprite3D, time_neutral: bool) -> void:
	if time_neutral:
		time_neutral_effects = time_neutral_effects.filter(func(a): return a != animator)
	animator.queue_free()
	
func _on_time_scale_set(time_scale: float) -> void:
	for animator in time_neutral_effects:
		if time_scale <= 0.0:
			animator.pause()
		else:
			animator.play()
			animator.speed_scale = 1.0 / time_scale
	
