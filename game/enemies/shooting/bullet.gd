extends Node3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

signal bullet_hit(bullet: Bullet, hit: Node3D)

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 1.0

@export var shape_cast: ShapeCast3D = null
@export var mesh: MeshInstance3D = null

var distance_covered: float = 0.0
	
func _ready() -> void:
	distance_covered = 0.0

func _physics_process(time_delta: float) -> void:
	var step_delta_size := speed * time_delta * SPEED_MULTIPLIER
	position += step_delta_size * transform.basis.y 
	distance_covered += step_delta_size
	if distance_covered > max_distance_coverage:
		_dissolve_self()
		
	if shape_cast:
		_handle_shape_cast(step_delta_size)

func _handle_shape_cast(step_delta_size: float) -> void:
	shape_cast.target_position.y = -step_delta_size

	var hits := shape_cast.collision_result
	
#	DEBUG
	print(hits)
	
	for hit in hits:
		var collider = hit.collider
		if collider is Node3D:
			print("nam: ", collider.name)
			
			bullet_hit.emit(self, collider)
			
	if !hits.is_empty():
		_dissolve_self()
	
func _dissolve_self() -> void:
	if !shape_cast:
		return
		
	shape_cast.queue_free()

	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
#		TODO: tween that

		mesh_material.albedo_color.a = 0.0
	
