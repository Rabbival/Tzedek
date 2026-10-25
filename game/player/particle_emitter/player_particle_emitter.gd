extends Node3D
class_name PlayerParticleEmitter

@export var dash_charge_effect: GPUParticles3D = null

func _ready() -> void:
	dash_charge_effect.emitting = false
	
func configure(player: Player) -> void:
	player.charge_fraction_updated_signal().connect(_on_dash_charge_fraction_update)
	
func _on_dash_charge_fraction_update(fraction: float) -> void:
	pass
