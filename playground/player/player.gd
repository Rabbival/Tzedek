extends Node3D
class_name Player

@export var _rotation_duration: float = 0.1
@export var _camera: Camera3D = null

var _movement: PlayerMovement = null

func _ready() -> void:
	var scene_tree = get_tree()
	_movement = PlayerMovement.new(scene_tree, self, _camera, _rotation_duration)

func _input(event: InputEvent) -> void:
	_movement.handle_input(event)
