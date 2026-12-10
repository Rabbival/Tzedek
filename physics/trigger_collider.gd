extends Area3D
class_name TriggerCollider

signal velocity_application_request(velocity: Vector3)

func request_velocity_application(velocity: Vector3) -> void:
	velocity_application_request.emit(velocity)
	
func set_active(active: bool) -> void:
	monitorable = active
	monitoring = active
