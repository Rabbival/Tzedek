class_name BulletType

enum Type{
	TEST = 0,
	SECOND = 1
}

var _type: Type = Type.TEST

func _init(type: Type) -> void:
	_type = type

func get_type() -> Type:
	return _type
