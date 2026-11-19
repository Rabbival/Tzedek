class_name AudioTweenMaker

static func fade_out_and_destroy(
	stream_player: AudioStreamPlayer3D,
	duration: float
) -> Tween:
	var tween := fade_to_volume(
		stream_player,
		0.0,
		duration
	)
	tween.tween_callback(func(): stream_player.queue_free())
	
	return tween
	
static func fade_to_volume(
	stream_player: AudioStreamPlayer3D,
	target_volume: float,
	duration: float
) -> Tween:
	var tween := stream_player.create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.tween_method(
		func(value: float): stream_player.volume_linear = value, 
		stream_player.volume_linear, 
		target_volume, 
		duration
	)
	
	return tween
