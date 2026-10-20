extends CharacterBody3D
class_name Player

@export var _camera: Camera3D = null

@export var _movement_config: PlayerMovementConfig = null

@export var _debug_cube: MeshInstance3D = null

var _movement: PlayerMovement = null

func _ready() -> void:
	var scene_tree = get_tree()
	_movement = PlayerMovement.new(
		scene_tree, 
		self, 
		_camera, 
		_movement_config,
		_debug_cube
	)

func _input(event: InputEvent) -> void:
	if get_viewport().is_input_handled():
		return
		
	_movement.handle_input(event)
	
func _process(delta: float) -> void:
	_movement.handle_process(delta)

func _physics_process(delta: float) -> void:
	_movement.handle_physics_process(delta)
