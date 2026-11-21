extends Resource
class_name PlayerBlastAreaConfig

@export var blast_duration: float = 0.2
@export var required_energy_for_full_attack: float = 42.0
@export var blast_damage_causer: DamageCauserConfig = null
@export var color_when_blast_unavailable: Color = Color.TRANSPARENT
@export var unavailable_indication_duration: float = 0.1

func _init(
	provided_blast_duration: float = 0.2,
	provided_required_energy_for_full_attack: float = 42.0,
	provided_blast_damage_causer: DamageCauserConfig = null,
	provided_color_when_blast_unavailable: Color = Color.TRANSPARENT,
	provided_unavailable_indication_duration: float = 0.1
) -> void:
	blast_duration = provided_blast_duration
	required_energy_for_full_attack = provided_required_energy_for_full_attack
	blast_damage_causer = provided_blast_damage_causer
	color_when_blast_unavailable = provided_color_when_blast_unavailable
	unavailable_indication_duration = provided_unavailable_indication_duration
