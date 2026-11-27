class_name ConnectionParticlesManager

var _effect: GPUParticles3D = null
var _location_node: Node3D = null 
var _connected_node: Node3D = null 
var _distance_for_default_scale: float = 100.0
var _should_run: bool = true

func _init(
	effect: GPUParticles3D,
	location_node: Node3D,
	connected_node: Node3D
) -> void:
	_effect = effect
	_location_node = location_node
	_connected_node = connected_node
	
	var material = _effect.process_material
	if material is ParticleProcessMaterial:
#		delta_x = (v0 * t) + (0.5 * a * t^2)
		_distance_for_default_scale = 0.5 * material.gravity.y * pow(_effect.lifetime, 2)
		
	location_node.tree_exited.connect(_handle_tree_exit)
	connected_node.tree_exited.connect(_handle_tree_exit)
		
	_should_run = true
	_effect.emitting = true
	
func handle_physics_process(_delta: float) -> void:
	if _effect.is_inside_tree():
		_effect.position = _location_node.global_position
		
	if !_should_run:
		return 

	var at_your_z := Vec3.with_depth(_connected_node.global_position, _effect.position.z)
	_effect.look_at(at_your_z, Vector3.UP)
	
func _handle_tree_exit() -> void:
	if !_should_run:
		return
		
	_should_run = false
	_effect.emitting = false
	
	var effect_killer := Timer.new()
	_effect.add_child(effect_killer)
	effect_killer.wait_time = _effect.lifetime
	effect_killer.one_shot = true
	effect_killer.start()
	effect_killer.timeout.connect(func(): _effect.queue_free())
	
