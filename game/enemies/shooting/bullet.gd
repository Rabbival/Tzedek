extends Area3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

@export var mesh: MeshInstance3D = null

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 0.1
@export var damage_causer_config: DamageCauserConfig = DamageCauserConfig.new()

var _distance_covered: float = 0.0
var _mesh_material: StandardMaterial3D = null
var _damage_causer: DamageCauser = null
	
func _ready() -> void:
	_distance_covered = 0.0
	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
	_damage_causer = DamageCauser.from_config(self, damage_causer_config)
	
	body_entered.connect(_on_body_entered)

func _physics_process(time_delta: float) -> void:
	var step_delta_size := speed * time_delta * SPEED_MULTIPLIER
	position += step_delta_size * transform.basis.y 
	_distance_covered += step_delta_size
	if monitoring and _distance_covered > max_distance_coverage:
		dissolve()

func _on_body_entered(body: Node3D) -> void:
	GlobalSignals.bullet_hit.emit(self, body)
	dissolve.call_deferred()
	
func dissolve() -> void:
	monitoring = false
	monitorable = false

	var dissolve_tween = create_tween()
	dissolve_tween.set_ease(Tween.EASE_OUT)
	dissolve_tween.set_trans(Tween.TRANS_CUBIC)
	dissolve_tween.tween_method(
		_set_alpha, 
		_mesh_material.albedo_color.a, 
		0.0,
		dissolve_duration
	)
	dissolve_tween.tween_callback(func(): queue_free())
	
func _set_alpha(value: float) -> void:
	_mesh_material.albedo_color.a = value

func get_damage_causer() -> DamageCauser:
	return _damage_causer

func directed_velocity() -> Vector3:
	return speed * transform.basis.y 
