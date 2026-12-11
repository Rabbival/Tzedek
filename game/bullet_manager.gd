extends Node3D
class_name BulletManager

@export var max_bullets_of_type: int = 300

var _inactive_bullets: Dictionary[BulletType.Type, BulletArray] = {}

func _ready() -> void:
	Game.active_level_set.connect(_on_level_set)

func _on_level_set(level: Level) -> void:
	if level:
		_spawn_inactive_bullets()
		
func _spawn_inactive_bullets() -> void:
	for type in BulletType.Type.values():
		var bullets_of_type: Array[Bullet] = []
		for index in range(max_bullets_of_type):
			var bullet = _spawn_inactive_bullet(type, index)
			bullets_of_type.push_front(bullet)
		_inactive_bullets[type] = BulletArray.new(bullets_of_type)

func _spawn_inactive_bullet(type: BulletType.Type, index: int) -> Bullet:
	var bullet_scene: PackedScene = SceneByKey.bullet_by_type.get(type)
	var bullet: Bullet = bullet_scene.instantiate()
	assert(bullet)
	add_child(bullet)
	bullet.name = str(BulletType.Type.keys()[type]) + " bullet "+ str(index)
	bullet.set_type(BulletType.new(type))
	bullet.deactivate()
	return bullet

func activate_bullet(
	bullet_type: BulletType.Type, 
	shot_direction: Vector3, 
	shot_location: Vector3
) -> void:
	var bullet = _inactive_bullets[bullet_type].array.pop_front()
	assert(bullet)
	bullet.position = shot_location
	var angle_from_y := Vector3.UP.signed_angle_to(shot_direction, Vector3.BACK)
	bullet.rotate_z(angle_from_y)
	bullet.reset()
	
func register_bullet_inactive(bullet: Bullet) -> void:
	var type = bullet.get_type()
	if type:
		_inactive_bullets[type.get_type()].array.push_front(bullet)
