extends Resource
class_name PlayerBlastAreaConfig

@export var blast_duration: float = 0.2
@export var required_energy_for_full_attack: float = 50.0
@export var required_blast_fraction_for_bullet_dissolve: float = 0.8
@export var blast_damage_causer: DamageCauserConfig = null

func _init(
	provided_blast_duration: float = 0.2,
	provided_required_energy_for_full_attack: float = 50.0,
	provided_required_blast_fraction_for_bullet_dissolve: float = 0.8,
	provided_blast_damage_causer: DamageCauserConfig = null
) -> void:
	blast_duration = provided_blast_duration
	required_energy_for_full_attack = provided_required_energy_for_full_attack
	required_blast_fraction_for_bullet_dissolve = provided_required_blast_fraction_for_bullet_dissolve
	blast_damage_causer = provided_blast_damage_causer
