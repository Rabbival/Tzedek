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
		_distance_for_default_scale = (
			0.5 
			* absf(material.gravity.z) 
			* pow(_effect.lifetime, 2)
		)
		
	location_node.tree_exited.connect(_on_location_tree_exit)
	connected_node.tree_exited.connect(_on_connected_tree_exit)
		
	_should_run = true
	_effect.emitting = true
	
func handle_physics_process(_delta: float) -> void:
	if _effect.is_inside_tree():
		_effect.position = _location_node.global_position
		
	if !_should_run:
		return 

	var at_your_z := Vec3.with_depth(_connected_node.global_position, _effect.position.z)
	if at_your_z == _effect.position:
		return
		
	_effect.look_at(at_your_z, Vector3.FORWARD)
	var delta_on_plane := at_your_z - _effect.position
	var relative_scale := delta_on_plane.length() / _distance_for_default_scale
	_effect.scale.z = relative_scale
	
func _on_connected_tree_exit() -> void:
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
	
func _on_location_tree_exit() -> void:
	_should_run = false
