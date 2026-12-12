extends Node3D
class_name BulletManager

@export var max_bullets_of_type: int = 300

var _inactive_bullets: Dictionary[BulletType.Type, BulletArray] = {}

func _ready() -> void:
	for type in BulletType.Type.values():
		_inactive_bullets[type] = BulletArray.new([])

func activate_bullet(
	bullet_type: BulletType.Type, 
	shot_direction: Vector3, 
	shot_location: Vector3
) -> void:
	var bullet = _inactive_bullets[bullet_type].array.pop_front()
	if !bullet:
		bullet = _spawn_inactive_bullet(bullet_type)
	bullet.position = shot_location
	var angle_from_y := Vector3.UP.signed_angle_to(shot_direction, Vector3.BACK)
	bullet.rotate_z(angle_from_y)
	bullet.reset()
	
func _spawn_inactive_bullet(type: BulletType.Type) -> Bullet:
	var bullet_scene: PackedScene = SceneByKey.bullet_by_type.get(type)
	var bullet: Bullet = bullet_scene.instantiate()
	assert(bullet)
	add_child(bullet)
	bullet.name = str(BulletType.Type.keys()[type]) + " bullet"
	bullet.set_type(BulletType.new(type))
	bullet.deactivate()
	return bullet
	
func register_bullet_inactive(bullet: Bullet) -> void:
	var type = bullet.get_type()
	if type:
		_inactive_bullets[type.get_type()].array.push_front(bullet)
