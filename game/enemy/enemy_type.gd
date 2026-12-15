class_name EnemyType

enum Type{
	TEST = 0,
	FIRST = 1,
	ADVANCED = 2,
	TRIANGLE = 3
}

var _type: Type = Type.TEST

func _init(type: Type) -> void:
	_type = type

func energy_on_death() -> float:
	match _type:
		Type.TEST:
			return 30.0
		Type.FIRST:
			return 15.0
		Type.ADVANCED:
			return 50.0
		Type.TRIANGLE:
			return 80.0
		_: 
			push_error("unimpl enemy type energy_on_death")
			return 0.0

func health_on_death() -> int:
	match _type:
		Type.TEST:
			return 4
		Type.FIRST:
			return 2
		Type.ADVANCED:
			return 10
		Type.TRIANGLE:
			return 16
		_: 
			push_error("unimpl enemy type health_on_death")
			return 0

func get_type() -> Type:
	return _type
