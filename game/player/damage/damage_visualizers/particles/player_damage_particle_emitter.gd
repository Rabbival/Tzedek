class_name PlayerDamageParticleEmitter

var _debris_effect: GPUParticles3D = null
var _energy_effect: GPUParticles3D = null

var _config: PlayerDamageParticlesConfig = null

func _init(
	signals: PlayerSignals,
	config: PlayerDamageParticlesConfig,
	debris_effect: GPUParticles3D,
	energy_effect: GPUParticles3D,
) -> void:
	_config = config
	_debris_effect = debris_effect
	_energy_effect = energy_effect
	
	signals.player_took_damage.connect(_on_player_took_damage)
	
	_debris_effect.emitting = false
	_energy_effect.emitting = false
	
func _on_player_took_damage(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	var max_health = to.get_max_health()
	var amount_ratio = 1.0
	if !to.dead():
		var damage_ratio = float(damage_taken) / float(max_health)
		amount_ratio = minf(
			damage_ratio * _config.amount_ratio_multiplier, 
			1.0
		)
	
	for effect in [_debris_effect, _energy_effect]:
		effect.amount_ratio = amount_ratio
		effect.emitting = true
