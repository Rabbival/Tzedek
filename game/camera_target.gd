extends Node3D
class_name CameraTarget

@export var dead_zone_radius: float = 50.0
@export var distance_from_dead_zone_multiplier: float = 0.4
@export var max_final_delta_size: float = 80.0

var _player: Player = null

func _ready() -> void:
	if Game.running_on_steam_deck():
		return
		
	Game.active_level_set.connect(_on_level_set)
	CustomCursor.mouse_position_updated.connect(_on_cursor_position_set)
	
func _on_level_set(level: Level) -> void:
	if level:
		if level.get_player():
			_player = level.get_player()
		else:
			level.player_set.connect(func(player: Player): _player = player)

func _on_cursor_position_set(cursor_position: Vector2) -> void:
	if !_player:
		return
	
	_recalculate_position(cursor_position)

func _physics_process(_delta: float) -> void:
	if _player.velocity.is_zero_approx():
		return
	
	_recalculate_position(Vec3.truncate(CustomCursor.position))
	
func _recalculate_position(cursor_position: Vector2) -> void:
	var cursor_player_delta := cursor_position - Vec3.truncate(_player.position)
	var cursor_distance_from_dead_zone_edge := maxf(cursor_player_delta.length() - dead_zone_radius, 0.0)
	var final_delta_size = clampf(
		cursor_distance_from_dead_zone_edge * distance_from_dead_zone_multiplier,
		0.0,
		max_final_delta_size
	)
	var target_delta_2d = final_delta_size * cursor_player_delta.normalized()
	position = _player.position + Vec2.extend(target_delta_2d, 0.0)
