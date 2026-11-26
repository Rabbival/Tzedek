extends Node3D
class_name DeathEnergyParent

const LENGTH_OF_JOURENY_MULTIPLIER: float = 0.92

var _start_position: Vector3 = Vector3.ZERO
var _time_existing: float = 0.0
var _existence_time: float = 1.0
var _her_ship: HerShip = null

func _init(
	start_position: Vector3,
	death_energy_duration: float
) -> void:
	_start_position = start_position
	position = start_position
	_existence_time = death_energy_duration
	_time_existing = 0.0
	_her_ship = Game.get_level().get_her_ship()
	
func _process(delta: float) -> void:
	_time_existing += delta
	var progress := _time_existing / _existence_time
	position = _start_position + (
		LENGTH_OF_JOURENY_MULTIPLIER 
		* progress 
		* (_her_ship.position - _start_position)
	)
	
	
