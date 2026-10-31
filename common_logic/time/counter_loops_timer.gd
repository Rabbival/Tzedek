extends Node
class_name CounterLoopsTimer

signal loop_finished(loops_left: int)
signal finished

var _timer: Timer = null
var _loops_left: int = 1

func _init(
	loop_duration: float,
	loops_count: int
) -> void:
	_timer = Timer.new()
	_timer.wait_time = max(loop_duration, 0)
	_timer.timeout.connect(_on_loop_done)
	_timer.one_shot = false
	add_child(_timer)
	
	_loops_left = max(loops_count, 1)
	
func start() -> void:
	_timer.start()
	
func _on_loop_done() -> void:
	_loops_left -= 1
	loop_finished.emit(_loops_left)
	if _loops_left <= 0:
		finished.emit()
		queue_free()
