extends Node3D
class_name Player

@export var _camera: Camera3D = null

@export_category("movement")
@export var _rotation_duration: float = 0.06
@export var _time_to_full_dash_charge: float = 1.0


var _movement: PlayerMovement = null

func _ready() -> void:
	var scene_tree = get_tree()
	var movement_config = PlayerMovementConfig.new(_rotation_duration, _time_to_full_dash_charge)
	_movement = PlayerMovement.new(scene_tree, self, _camera, movement_config)

func _input(event: InputEvent) -> void:
	if get_viewport().is_input_handled():
		return
		
	_movement.handle_input(event)
	
func _process(delta: float) -> void:
	_movement.handle_process(delta)
