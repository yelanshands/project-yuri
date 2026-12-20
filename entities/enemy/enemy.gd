extends CharacterBody3D

@onready var player: CharacterBody3D = globals.player
@onready var mesh: MeshInstance3D = $Mesh

const SPEED: float = 8.0
const FRICTION: float = 8.0

const TURN_SPEED: float = 7.0

const JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

const SPRINT_VELOCITY: float = 4.0
const SPRINT_ACCEL: float = 17.0

var sprinting: bool = false
var sprint_boost: Vector3 = Vector3.ZERO
var last_direction: Vector3 = Vector3.ZERO

var inventory_dict: Dictionary[String, int] = {}

var max_health: int = 100
var health: int = max_health
var dead: bool = false

var entities_nearby: Array[Node3D] = []

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func update_health(amount: int, setting: bool = false):
	health = clamp(amount if setting else (health + amount), 0, max_health)
	
	#health_bar.update_health(health)
	
	if health <= 0:
		die()
	
func die() -> void:
	dead = true
	print(name + " dead.")
	
func _physics_process(delta: float) -> void:
	if not dead:
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		var direction := global_position.direction_to(player.global_position).normalized()
		var target_rot := atan2(-direction.x, -direction.z)
		
		if direction.length() > 0.0:
			mesh.rotation.y = globals.lerpcap(mesh.rotation.y, target_rot, TURN_SPEED * delta, true)
			last_direction = direction
		
		if not sprinting:
			if direction.length() > 0.0:
				velocity.x = globals.lerpcap(velocity.x, direction.x * SPEED, VELOCITY_CHANGE * delta)
				velocity.z = globals.lerpcap(velocity.z, direction.z * SPEED, VELOCITY_CHANGE * delta)
			elif is_on_floor():
				velocity.x = globals.lerpcap(velocity.x, 0.0, VELOCITY_CHANGE * delta)
				velocity.z = globals.lerpcap(velocity.z, 0.0, VELOCITY_CHANGE * delta)
				
		if sprinting:
			sprint_boost = globals.lerpcap(sprint_boost, Vector3.ZERO, SPRINT_ACCEL * delta)
			velocity += sprint_boost
			
			if sprint_boost.is_zero_approx():
				sprinting = false
				sprint_boost = Vector3.ZERO
		
		if not is_on_floor():
			velocity += get_gravity() * delta
			
		if velocity.is_zero_approx():
			velocity = Vector3.ZERO
			
		move_and_slide()
		
func jump() -> bool:
	if not is_on_floor():
		return false

	velocity.y = JUMP_VELOCITY
	
	return true

	move_and_slide()
	return true
	
func sprint() -> bool:
	if sprinting:
		return false
	
	if Vector2(velocity.x, velocity.z).length() > 0.0:
		sprinting = true
		sprint_boost = (Vector3(last_direction.x, 0.0, last_direction.z)).normalized() * SPRINT_VELOCITY
	
	return true 

func _on_area_body_entered(body: Node3D) -> void:
	if body != self:
		entities_nearby.append(body)
	print(entities_nearby)

func _on_area_body_exited(body: Node3D) -> void:
	entities_nearby.erase(body)
	print(entities_nearby)
