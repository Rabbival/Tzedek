extends CharacterBody3D
class_name TestEnemy

@export var trigger_collider: Area3D = null
@export var velocity_damp_factor: float = 0.84

func _ready() -> void:
	trigger_collider.body_entered.connect(_on_trigger_area_entered)

	var velocity_damper = VelocityDamper.new(self, velocity_damp_factor)
	add_child(velocity_damper)

func _physics_process(_delta: float) -> void:
	move_and_slide()

func _on_trigger_area_entered(body: Node3D):
	if body == self:
		return 
	
	if body is Player:
		_on_player_intersection(body)
		
func _on_player_intersection(player: Player) -> void:
	velocity += player.velocity
