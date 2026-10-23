extends CharacterBody3D
class_name TestEnemy

@export var trigger_collider: TriggerCollider = null
@export var mesh_parent: MeshParent = null

@export var velocity_damp_factor: float = 0.84
@export var damage_taker_config: DamageTakerConfig = null

var _damage_taker: DamageTaker = null
var _status_visualizer: EnemyStatusVisualizer = null

func _ready() -> void:
	trigger_collider.body_entered.connect(_on_trigger_area_entered)
	trigger_collider.velocity_application_request.connect(_on_velocity_application_request)

	_damage_taker = DamageTaker.from_config(damage_taker_config)
	_damage_taker.killed.connect(_on_death)
	
	_status_visualizer = EnemyStatusVisualizer.new(mesh_parent.mesh, _damage_taker)
	
	var velocity_damper = VelocityDamper.new(self, velocity_damp_factor)
	add_child(velocity_damper)
	

func _physics_process(_delta: float) -> void:
	move_and_slide()

func _on_trigger_area_entered(body: Node3D) -> void:
	if body == self:
		return 
	
	if body is Player:
		_on_player_intersection(body)
	
func _on_player_intersection(player: Player) -> void:
	velocity += player.velocity
	_damage_taker.take_damage(player.damage_causer())
	
func _on_velocity_application_request(velocity_to_apply: Vector3) -> void:
	velocity += velocity_to_apply

func _on_death(_by: DamageCauser) -> void:
	queue_free()
