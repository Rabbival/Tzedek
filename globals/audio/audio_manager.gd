extends Node3D

const FRACTION_POWER_TO_ACCOUNT_FOR_DECIBEL_CONVERTION: float = 10.0

@export var fade_out_and_destroy_duration_on_tree_exit: float = 0.2

static var followed_by_stream: Dictionary[AudioStreamPlayer3D, Node3D] = {}

func _ready() -> void:
	followed_by_stream = {}
	
	Game.game_pause_toggled.connect(_on_pause_toggle)
	Game.game_about_to_restart.connect(_drop_all_audio)
	
func _on_pause_toggle(paused: bool) -> void:
	for stream_player in followed_by_stream:
		stream_player.stream_paused = paused
		
func _drop_all_audio() -> void:
	for stream_player in followed_by_stream:
		fade_out_and_destroy(
			stream_player, 
			fade_out_and_destroy_duration_on_tree_exit
		)
	followed_by_stream = {}

func _physics_process(_delta: float) -> void:
	for stream_player in followed_by_stream:
		var followed = followed_by_stream.get(stream_player)
		if followed:
			stream_player.position = followed.global_position
		else:
			fade_out_and_destroy(stream_player, fade_out_and_destroy_duration_on_tree_exit)

func spawn_follower_stream_and_fade_in(
	stream: AudioStream,
	follow: Node3D,
	target_volume: float,
	fade_in_duration: float,
) -> AudioStreamPlayer3D:
	var newborn_stream := spawn_follower_stream_player(stream, follow)
	newborn_stream.volume_linear = 0.0
	fade_to_volume(
		newborn_stream,
		target_volume,
		fade_in_duration
	)
	return newborn_stream
	
func spawn_follower_stream_player(
	stream: AudioStream,
	follow: Node3D
) -> AudioStreamPlayer3D:
	var stream_player := AudioStreamPlayer3D.new()
	self.add_child(stream_player)
	stream_player.stream = stream
	followed_by_stream[stream_player] = follow
	stream_player.finished.connect(_clean_stream_player.bind(stream_player))
	stream_player.play()
	return stream_player
	
static func _clean_stream_player(stream_player: AudioStreamPlayer3D) -> void:
	followed_by_stream.erase(stream_player)
	stream_player.queue_free()

static func fade_out_and_destroy(
	stream_player: AudioStreamPlayer3D,
	duration: float
) -> Tween:
	var tween := fade_to_volume(
		stream_player,
		0.0,
		duration
	)
	tween.tween_callback(_clean_stream_player.bind(stream_player))
	
	return tween
	
static func fade_to_volume(
	stream_player: AudioStreamPlayer3D,
	target_volume: float,
	duration: float
) -> Tween:
	if !stream_player:
		return Tween.new()
		
	var tween := stream_player.create_tween()
	tween.tween_method(
		func(value: float): stream_player.volume_linear = power_linear_volume(value), 
		stream_player.volume_linear, 
		target_volume, 
		duration
	)
	
	return tween

static func power_linear_volume(linear_volume: float) -> float:
	return pow(linear_volume, FRACTION_POWER_TO_ACCOUNT_FOR_DECIBEL_CONVERTION)
