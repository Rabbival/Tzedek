extends CharacterBody3D
class_name Player

@export var movement_config: PlayerMovementConfig = null
@export var damage_config: PlayerDamageConfig = null
@export var area: Area3D = null

var _movement: PlayerMovement = null
var _damage: PlayerDamage = null

func _ready() -> void:
	_movement = PlayerMovement.new(
		self, 
		movement_config,
	)
	_damage = PlayerDamage.new(damage_config)

func _input(event: InputEvent) -> void:
	if get_viewport().is_input_handled():
		return
		
	_movement.handle_input(event)
	
func _process(delta: float) -> void:
	_movement.handle_process(delta)

func _physics_process(delta: float) -> void:
	_movement.handle_physics_process(delta)

func damage_causer() -> DamageCauser:
	return _damage._damage_causer
