class_name DamageTaker

signal took_damage(
	damage_taken: int, 
	from: DamageCauser, 
	to: DamageTaker,
)
signal healed(
	by: int,
	damage_taker: DamageTaker
)
signal killed(killed_by: DamageCauser)
signal toggled_active(active: bool)

var _max_health: int = 0
var _current_health: int = 0
var _owner: Node3D = null

var _damage_layers: int = 0
var _active: bool = true

func _init(
	max_health: int, 
	damage_layers: int,
	starts_active: bool,
	owner: Node3D
) -> void:
	_max_health = max(0, max_health)
	_current_health = _max_health
	_active = starts_active
	_damage_layers = damage_layers
	_owner = owner
	
static func from_config(config: DamageTakerConfig, owner: Node3D) -> DamageTaker:
	var summed_layers := 0
	for layer in config.damage_layers:
		summed_layers += layer
	return DamageTaker.new(
		config.max_health, 
		summed_layers,
		config.starts_active,
		owner
	)

func take_damage(
	from: DamageCauser
) -> bool:
	if !_should_run():
		return false
		
	var damagable := _damagable_by(from)
	if damagable:
		var new_health: int = max(0, _current_health - from._damage)
		var damage_taken := _current_health - new_health
		_current_health = new_health
		
		if _current_health <= 0:
			killed.emit(from)
		if damage_taken > 0:
			_report_taken_damage(damage_taken, from)
			return true
			
	return false

func _damagable_by(from: DamageCauser) -> bool:
	return _damage_layers && from._causes_damage_to != 0
	
func _report_taken_damage(damage_taken: int, from: DamageCauser) -> void:
	took_damage.emit(
		damage_taken, 
		from, 
		self
	)
	GlobalSignals.a_damage_taker_took_damage.emit(
		self,
		from
	)
	
func heal(health: int) -> int:
	if _current_health >= _max_health or !_should_run():
		return 0
		
	var previous_health := _current_health
	_current_health = mini(_current_health + health, _max_health)
	var health_healed := _current_health - previous_health
	healed.emit(health_healed, self)
	return health_healed

func dead() -> bool:
	return _current_health <= 0

func get_max_health() -> int:
	return _max_health
	
func get_current_health() -> int:
	return _current_health

func is_active() -> bool:
	return _active
	
func set_active(new_active: bool) -> void:
	if new_active != _active:
		toggled_active.emit(new_active)
		_active = new_active

func remaining_health_ratio() -> float:
	return float(_current_health)/float(_max_health)

func _should_run() -> bool:
	return _active and !dead()

func get_owner() -> Node3D:
	return _owner
