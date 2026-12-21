extends CharacterBody3D

@onready var player: CharacterBody3D = globals.player
@onready var mesh: MeshInstance3D = $Mesh
@onready var player_ray_cast: RayCast3D = $PlayerRayCast
@onready var player_detection: CollisionShape3D = $Area/Collision

@onready var stamina_regen_timer: Timer = $StaminaRegen
@onready var health_bar: TextureProgressBar = $InfoDisplay/SubViewport/Center/HealthUI/HealthBar

var detection_distance: float = 10.0
var tracking_distance: float = 20.0

var SPEED: float = 3.0
const FRICTION: float = 8.0

const TURN_SPEED: float = 7.0

var JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

var SPRINT_VELOCITY: float = 3.5
const SPRINT_ACCEL: float = 17.0
var SPRINT_THRESHOLD: float = 10.0
var SPRINT_COST: float = 15.0

var sprinting: bool = false
var sprint_boost: Vector3 = Vector3.ZERO
var last_direction: Vector3 = Vector3.ZERO

var inventory_dict: Dictionary[String, int] = {}

var MAX_HEALTH: int = 100
var health: int = MAX_HEALTH
var dead: bool = false

var MAX_STAMINA: float = 50.0
var stamina: float = MAX_STAMINA
var STAMINA_REGEN: float = 3.0
var STAMINA_REGEN_INTERVAL: float = 0.5

var entities_nearby: Array[Node3D] = []
var last_player_position: Vector3
var player_seen: bool = false
var player_targeted: bool = false

func _ready() -> void:
	stamina_regen_timer.wait_time = STAMINA_REGEN_INTERVAL
	last_player_position = global_position
	player_ray_cast.target_position.x = tracking_distance
	player_detection.shape.radius = detection_distance

func _process(delta: float) -> void:
	if player in entities_nearby or player_targeted:
		player_seen = false
		var direction := player.global_position - player_ray_cast.global_position
		player_ray_cast.global_rotation.y = atan2(-direction.x, -direction.z)
		player_ray_cast.force_raycast_update()
		if player_ray_cast.is_colliding() and player_ray_cast.get_collider() == player:
			last_player_position = player.global_position
			player_seen = true
		else:
			player_targeted = false
	
func _physics_process(delta: float) -> void:
	if not dead:
		var direction := global_position.direction_to(last_player_position).normalized()
		var target_rot := atan2(-direction.x, -direction.z)
		
		if direction.length() > 0.0 or player_seen:
			mesh.rotation.y = globals.lerpcap(mesh.rotation.y, target_rot, TURN_SPEED * delta, true)
			last_direction = direction
			
		if player_seen:
			if global_position.distance_to(player.global_position) >= SPRINT_THRESHOLD:
				sprint()
		
		if not sprinting:
			if direction.length() > 0.0 and player_seen:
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
	
	move_and_slide()
	return true
	
func sprint() -> bool:
	if sprinting or stamina < SPRINT_COST:
		return false

	if Vector2(velocity.x, velocity.z).length() > 0.0:
		stamina -= SPRINT_COST
		print(global_position.distance_to(player.global_position), stamina)
		sprinting = true
		sprint_boost = (Vector3(last_direction.x, 0.0, last_direction.z)).normalized() * SPRINT_VELOCITY
	
	return true 

func update_health(amount: int, setting: bool = false):
	health = clamp(amount if setting else (health + amount), 0, MAX_HEALTH)
	
	health_bar.update_health(health)
	
	if health <= 0:
		die()
	
func die() -> void:
	dead = true
	print(name + " dead.")
	
func _on_area_body_entered(body: Node3D) -> void:
	if body != self and body.is_in_group("targetable"):
		entities_nearby.append(body)
	print(entities_nearby)

func _on_area_body_exited(body: Node3D) -> void:
	entities_nearby.erase(body)
	if body == player and player_seen:
		player_targeted = true
	print(entities_nearby)
	
func _on_stamina_regen_timer() -> void:
	if stamina < MAX_STAMINA:
		stamina = clamp(stamina + STAMINA_REGEN, 0.0, MAX_STAMINA)
