extends Area3D
class_name PlayerBlastArea

var _player: Player = null
	
func configure(player: Player) -> void:
	_player = player

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("BLAST"):
#		TODO
		print("blastin")

func handle_physics_process(_delta: float) -> void:
	if _player:
		global_position = _player.position
