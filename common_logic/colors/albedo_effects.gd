class_name AlbedoEffectMaker

var _mesh: MeshInstance3D = null
var _mesh_material: StandardMaterial3D = null
var _mesh_original_color: Color = Color.WHITE

var _fade_out_tween: Tween = null

func _init(mesh: MeshInstance3D) -> void:
	_mesh = mesh
	var mesh_material = _mesh.mesh.surface_get_material(0)
	if mesh_material is StandardMaterial3D:
		_mesh_material = mesh_material
		_mesh_original_color = mesh_material.albedo_color

	Game.game_about_to_restart.connect(
		_revert_color_to_default
	)

func flash_color(
	color: Color, 
	flash_duration: float,
	revert_once_done: bool
) -> Timer:
	_mesh_material.albedo_color = color
	
	var flash_canceler := Timer.new()
	_mesh.add_child(flash_canceler)
	flash_canceler.wait_time = flash_duration
	flash_canceler.one_shot = true
	flash_canceler.start()
	
	if revert_once_done:
		flash_canceler.timeout.connect(_revert_color_to_default)
	
	return flash_canceler
	
func flash_continuously(
	color_to_flash: Color,
	full_duration: float,
	how_many_flashes: int
) -> CounterLoopsTimer:
	var set_color_by_flash := func(loops_left: int):
		match loops_left:
			var loops when loops % 2 == 0:
				_mesh_material.albedo_color = color_to_flash
			_:
				_mesh_material.albedo_color = _mesh_original_color
				
	var loop_count := how_many_flashes * 2
	var loop_duration := full_duration / loop_count
	
	var flasher := CounterLoopsTimer.new(loop_duration, loop_count)
	_mesh.add_child(flasher)
	flasher.start()
	flasher.loop_finished.connect(set_color_by_flash)
	flasher.finished.connect(_revert_color_to_default)
	
	_mesh_material.albedo_color = color_to_flash
	
	return flasher
	
func _revert_color_to_default() -> void:
	_mesh_material.albedo_color = _mesh_original_color

func fade_out_and_destroy(duration: float) -> void:
	if _fade_out_tween:
		return 
		
	_fade_out_tween = _mesh.create_tween()
	_fade_out_tween.tween_method(
		func(color: Color): _mesh_material.albedo_color = color, 
		_mesh_material.albedo_color,
		Color.TRANSPARENT,
		duration
	)
	_fade_out_tween.tween_callback(func(): _mesh.queue_free())
	
