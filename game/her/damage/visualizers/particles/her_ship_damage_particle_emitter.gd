class_name HerShipDamageParticleEmitter

var _debris_effect: GPUParticles3D = null
var _energy_effect: GPUParticles3D = null
var _ring_effect: GPUParticles3D = null

var _ship: HerShip = null
var _config: HerShipDamageParticlesConfig = null

func _init(
	ship: HerShip,
	config: HerShipDamageParticlesConfig,
	debris_effect: GPUParticles3D,
	energy_effect: GPUParticles3D,
	ring_effect: GPUParticles3D
) -> void:
	_ship = ship
	_config = config
	_debris_effect = debris_effect
	_energy_effect = energy_effect
	_ring_effect = ring_effect
	
	ship.signals().took_damage.connect(_on_ship_took_damage)
	
	_debris_effect.emitting = false
	_energy_effect.emitting = false
	_ring_effect.emitting = false
	
func _on_ship_took_damage(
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
	instantiate_effect(
		_ring_effect,
		1.0
	)

func instantiate_effect(
	effect: GPUParticles3D,
	amount_ratio: float
) -> void:
	var new_instance: GPUParticles3D = effect.duplicate()
	new_instance.amount_ratio = amount_ratio
	new_instance.emitting = true
	_ship.add_child(new_instance)
	new_instance.finished.connect(func(): new_instance.queue_free())
