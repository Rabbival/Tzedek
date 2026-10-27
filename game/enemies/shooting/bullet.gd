extends Area3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

signal bullet_hit(bullet: Bullet, hit: Node3D)

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 1.0

@export var mesh: MeshInstance3D = null

var distance_covered: float = 0.0
	
func _ready() -> void:
	distance_covered = 0.0
	body_entered.connect(_on_body_entered)

func _physics_process(time_delta: float) -> void:
	var step_delta_size := speed * time_delta * SPEED_MULTIPLIER
	position += step_delta_size * transform.basis.y 
	distance_covered += step_delta_size
	if monitoring and distance_covered > max_distance_coverage:
		_dissolve_self()

func _on_body_entered(body: Node3D) -> void:
	bullet_hit.emit(self, body)
	_dissolve_self.call_deferred()
	
func _dissolve_self() -> void:
	monitoring = false
	monitorable = false

	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
#		TODO: tween that

		mesh_material.albedo_color.a = 0.0
	
