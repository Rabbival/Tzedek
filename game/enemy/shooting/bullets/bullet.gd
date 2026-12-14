extends Area3D
class_name Bullet

const SPEED_MULTIPLIER: float = 60.0

@export var mesh: MeshInstance3D = null

@export var speed: float = 0.0
@export var max_distance_coverage: float = 300.0
@export var dissolve_duration: float = 0.1
@export var damage_causer_config: DamageCauserConfig = DamageCauserConfig.new()

var _original_rotation: Vector3 = Vector3.ZERO
var _distance_covered: float = 0.0
var _mesh_material: StandardMaterial3D = null
var _damage_causer: DamageCauser = null

var _type: BulletType = null
	
func _ready() -> void:
	var mesh_material = mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
		
	_original_rotation = rotation
	
	body_entered.connect(_on_body_entered)
	
	reset()
	
func reset() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	_distance_covered = 0.0
	_damage_causer = DamageCauser.from_config(self, damage_causer_config)
	monitoring = true
	monitorable = true
	rotation = _original_rotation
	_set_alpha(1.0)
	
func deactivate() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	monitoring = false
	monitorable = false
	_set_alpha(0.0)
	
func set_type(type: BulletType) -> void:
	_type = type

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
	dissolve_tween.tween_callback(_on_bullet_done_dissolving)
	
func _set_alpha(value: float) -> void:
	_mesh_material.albedo_color.a = value
	
func _on_bullet_done_dissolving() -> void:
	deactivate()
	Game.get_level().bullet_manager.register_bullet_inactive(self)

func get_damage_causer() -> DamageCauser:
	return _damage_causer

func directed_velocity() -> Vector3:
	return speed * transform.basis.y 

func get_type() -> BulletType:
	return _type
