class_name PlayerDamageParticleEmitter

var _debris_effect: GPUParticles3D = null
var _energy_effect: GPUParticles3D = null

var _player: Player = null
var _config: PlayerDamageParticlesConfig = null

func _init(
	player: Player,
	config: PlayerDamageParticlesConfig,
	debris_effect: GPUParticles3D,
	energy_effect: GPUParticles3D,
) -> void:
	_player = player
	_config = config
	_debris_effect = debris_effect
	_energy_effect = energy_effect
	
	player.signals().player_took_damage.connect(_on_player_took_damage)
	
	_debris_effect.emitting = false
	_energy_effect.emitting = false
	
func _on_player_took_damage(
	damage_taken: int, 
	_from: DamageCauser, 
	to: DamageTaker,
) -> void:
	var max_health := to.get_max_health()
	var modified_ratio := 1.0
	var damage_ratio := float(damage_taken) / float(max_health)
	if !to.dead():
		modified_ratio = minf(
			damage_ratio * _config.amount_ratio_multiplier, 
			1.0
		)
	
	instantiate_effect(
		_debris_effect,
		modified_ratio
	)
	instantiate_effect(
		_energy_effect,
		damage_ratio
	)

func instantiate_effect(
	effect: GPUParticles3D,
	amount_ratio: float
) -> void:
	var new_instance: GPUParticles3D = effect.duplicate()
	new_instance.amount_ratio = amount_ratio
	new_instance.emitting = true
	_player.add_child(new_instance)
	new_instance.finished.connect(func(): new_instance.queue_free())
