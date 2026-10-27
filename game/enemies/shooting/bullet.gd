extends Node3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 1.0

@export var area: Area3D = null
@export var mesh: MeshInstance3D = null

var distance_covered: float = 0.0
	
func _ready() -> void:
	area.body_entered.connect(_on_area_body_entered)
	distance_covered = 0.0

func _physics_process(time_delta: float) -> void:
	var step_delta_size := speed * time_delta * SPEED_MULTIPLIER
	position += step_delta_size * transform.basis.y 
	distance_covered += step_delta_size
	if distance_covered > max_distance_coverage:
		_dissolve_self()

func _on_area_body_entered(_body: Node3D) -> void:
	print("woah")
	
	_dissolve_self()
	
func _dissolve_self() -> void:
	if !area:
		return
		
	area.queue_free()

	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
#		TODO: tween that

		mesh_material.albedo_color.a = 0.0
	
