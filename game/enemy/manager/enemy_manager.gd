extends Node3D
class_name EnemyManager

@export var enemy_spawer_config: EnemySpawnerConfig = null
@export var damage_tracker_config: EnemyDamageTrackerConfig = null
@export var enemy_wave_tick_sound: AudioStream = null

var _spawner: EnemySpawner = null
var _damage_tracker: EnemyDamageTracker = null
var _enemy_waves_done: bool = false
var _level: Level = null

func _ready() -> void:
	_spawner = EnemySpawner.new(
		self,
		enemy_spawer_config.duplicate_deep()
	)
	_damage_tracker = EnemyDamageTracker.new(
		damage_tracker_config
	)
	GlobalSignals.an_enemy_finished_dying.connect(_on_enemy_done_dying)
	Game.active_level_set.connect(_on_level_set)
	_spawner.enemy_waves_done.connect(_on_enemy_waves_done)
	_spawner.background_progress_requested.connect(_on_background_progress_request)
	_spawner.ticked_seconds_until_next_wave.connect(_on_enemy_spawner_tick)
	
func _on_level_set(level: Level) -> void:
	_level = level
	
func _process(delta: float) -> void:
	_spawner.handle_process(delta)
	
func _physics_process(delta: float) -> void:
	_damage_tracker.handle_physics_process(delta)
	
func add_new_enemy(enemy: Enemy) -> void:
	add_child(enemy)
	_damage_tracker.connect_to_enemy(enemy.signals())
	
func _on_enemy_waves_done() -> void:
	_enemy_waves_done = true
	
func _on_enemy_done_dying(_enemy: Enemy) -> void:
	if _enemy_waves_done and _spawner.all_enemies_are_dead() and _level:
		_level.declare_complete()
		
func _on_background_progress_request() -> void:
	if _level:
		_level.request_background_camera_advancement()
		
func _on_enemy_spawner_tick(seconds_until_next_wave: int) -> void:
	var player := _level.get_player()
	if !player: 
		return
	if seconds_until_next_wave <= 3 and seconds_until_next_wave >= 1:
		AudioManager.spawn_follower_stream_player(enemy_wave_tick_sound, player)

func spawner_signal() -> Signal:
	var sig := Signal()
	if _spawner:
		sig = _spawner.ticked_seconds_until_next_wave
	return sig
	
func spawn_batch(batch: EnemySpawnBatch) -> void:
	_spawner.spawn_enemy_batch(batch)
