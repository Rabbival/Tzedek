extends Node3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0
const PLAYER_FRIENDLY_MASK: int = 1
const MAX_BULLET_HITS: int = 5

signal bullet_hit_something(bullet: Bullet, object_hit: Node3D)

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 1.0

@export var cast_shape: CollisionShape3D = null
@export var mesh: MeshInstance3D = null

var _active: bool = true
var _distance_covered: float = 0.0
	
func _ready() -> void:
	_distance_covered = 0.0
	_active = true

func _physics_process(time_delta: float) -> void:
	var step_delta_size := speed * time_delta * SPEED_MULTIPLIER
	var move_vector = step_delta_size * transform.basis.y 
	
	if _active:
		var dissolving = _check_passed_objects(move_vector)
		if !dissolving:
			_distance_covered += step_delta_size
			if _distance_covered > max_distance_coverage:
				_dissolve_self()
		
	position += move_vector
	

func _check_passed_objects(move_vector: Vector3) -> bool:
	var space_state := get_world_3d().direct_space_state
	
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = cast_shape.shape
	query.transform = Transform3D(Basis(), position)
	query.motion = move_vector
	#query.collision_mask = PLAYER_FRIENDLY_MASK
	
	var hits := space_state.intersect_shape(query, MAX_BULLET_HITS)
	var hit_an_object := not hits.is_empty()
	for hit in hits:
		var collider = hit.get("collider")
		if collider is Node3D:
#			DEBUG
			print("hit ", collider.name)

			bullet_hit_something.emit(self, collider)
		
	if hit_an_object:
		_dissolve_self()
		
	return hit_an_object

func _dissolve_self() -> void:
	_active = false

	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
#		TODO: tween that, and queue_free at the end

		mesh_material.albedo_color.a = 0.0
	
