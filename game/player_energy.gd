extends Node
class_name PlayerEnergyManager

signal current_energy_set(
	current_energy: float,
	energy_delta: float
)

@export var max_energy: float = 100
@export var fill_per_second: float = 5

var _current_energy: float = 0

func _ready() -> void:
	_current_energy = max_energy
	Game.active_level_set.connect(_on_active_level_set)
	GlobalSignals.an_enemy_died.connect(_on_enemy_death)

func _on_active_level_set(level: Level) -> void:
	if level:
		level.set_player_energy(self)
		
func _on_enemy_death(enemy: Enemy) -> void:
	_add_energy(enemy.energy_on_death())
		
func _process(delta: float) -> void:
	_add_energy(delta * fill_per_second)
		
func _add_energy(requested_energy: float) -> float:
	var previous_energy := _current_energy
	var unclamped := previous_energy + requested_energy
	_current_energy = clampf(unclamped, 0.0, max_energy)
	var energy_added := _current_energy - previous_energy
	if _current_energy > previous_energy:
		current_energy_set.emit(
			_current_energy,
			energy_added
		)
	return energy_added

func take_energy(requested_energy: float) -> float:
	var energy_taken := minf(requested_energy, _current_energy)
	_current_energy -= energy_taken
	if energy_taken > 0:
		current_energy_set.emit(
			_current_energy,
			-energy_taken
		)
	return energy_taken

func has_energy(energy: float) -> bool:
	return _current_energy >= energy
	
	
	
