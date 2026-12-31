extends CharacterBody3D

@onready var player: CharacterBody3D = globals.player
@onready var mesh: MeshInstance3D = $Mesh
@onready var player_ray_cast: RayCast3D = $PlayerRayCast
@onready var player_detection: CollisionShape3D = $Area/Collision

@onready var idle_timer: Timer = $IdleTimer
@onready var stamina_regen_timer: Timer = $StaminaRegen
@onready var health_bar: TextureProgressBar = $InfoDisplay/SubViewport/Center/HealthUI/HealthBar

const MIN_IDLE_INTERVAL: float = 3.0
const MAX_IDLE_INTERVAL: float = 5.0
const MAX_HOME_DISTANCE: float = 15.0
const MAX_HOME_ANGLE: float = PI/6
var target_idle_rot: float = 0.0
var still_idling: bool = false
var home_pos: Vector2 = Vector2.ZERO

var detection_distance: float = 10.0
var tracking_distance: float = 25.0

var SPEED: float = 4.0
const FRICTION: float = 8.0

const TURN_SPEED: float = 7.0

var JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

var SPRINT_VELOCITY: float = 4.0
const SPRINT_ACCEL: float = 17.0
var SPRINT_THRESHOLD: float = 3.0
var SPRINT_DAMAGE: float = 30.0

var sprinting: bool = false
var sprint_boost: Vector3 = Vector3.ZERO
var last_direction: Vector3 = Vector3.ZERO
var sprint_hit: bool = false

@export var MAX_HEALTH: int = 100
var health: int = MAX_HEALTH
var dead: bool = false

var MAX_STAMINA: float = 50.0
var stamina: float = MAX_STAMINA
var STAMINA_REGEN: float = 3.0
var STAMINA_REGEN_INTERVAL: float = 0.5

var SPRINT_COST: float = 15.0

const DEFAULT_RAY_Y_POS: float = 0.5
const PEEK_RAY_Y_POS: float = 1.0
const PLAYER_HEIGHT_DIFF_THRESHOLD: float = 0.2
const PLAYER_STACK_DIST_THRESHOLD: float = 1.0

var entities_nearby: Array[Node3D] = []
var last_player_position: Vector3
var player_seen: bool = false
var player_targeted: bool = false
var last_velocity: Vector3

var inventory_dict: Dictionary = {}
var enemy_type: String 

func _ready() -> void:
	enemy_type = name.rstrip("0123456789")
	stamina_regen_timer.wait_time = STAMINA_REGEN_INTERVAL
	last_player_position = player.global_position
	player_ray_cast.target_position.z = -tracking_distance
	player_detection.shape.radius = detection_distance
	home_pos = Vector2(global_position.x, global_position.z)

func _process(_delta: float) -> void:
	pass
	
func _physics_process(delta: float) -> void:
	if not dead:
		update_line_of_sight()
		
		var direction: Vector3
		var target_rot: float
		
		if player.piercing and player.enemy_pierce_area.overlaps_body(self):
			set_collision_mask_value(2, false)
			player.set_collision_mask_value(3, false)
		elif not get_collision_mask_value(2):
			set_collision_mask_value(2, true)
			player.set_collision_mask_value(3, true)
		
		if player_seen or player_targeted or player in entities_nearby:
			direction = global_position.direction_to(last_player_position).normalized()
			target_rot = atan2(-direction.x, -direction.z)
		else:
			if still_idling:
				direction = Vector3.ZERO
			else:
				direction = Vector3(-sin(target_idle_rot), 0.0, -cos(target_idle_rot))
			target_rot = target_idle_rot
		
		if direction.length() > 0.0 or player_seen:
			mesh.rotation.y = globals.lerpcap(mesh.rotation.y, target_rot, TURN_SPEED * delta, true)
			last_direction = direction
			
		if player_seen:
			var flat_distance := Vector2(global_position.x, global_position.z).distance_to(Vector2(player.global_position.x, player.global_position.z))
			
			if global_position.y < player.global_position.y and not globals.is_equal_threshold(
				global_position.y, player.global_position.y, PLAYER_HEIGHT_DIFF_THRESHOLD) and is_on_floor() and player.is_on_floor():
				jump()
				
			if flat_distance >= SPRINT_THRESHOLD or flat_distance < PLAYER_STACK_DIST_THRESHOLD:
				sprint()
		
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
			
		var speed := velocity.length()
		var pre_position := global_position
		if not player.dead:
			last_velocity = velocity
		
		move_and_slide()
		
		if sprinting:
			for index in get_slide_collision_count():
				var collider = get_slide_collision(index).get_collider()
				if collider.is_in_group("player"):
					var diff: float = speed - collider.velocity.length()
					if not sprint_hit:
						sprint_hit = true
						if diff > 0.0:
							collider.update_health(-maxi(1, (roundi(global_position.distance_to(pre_position) * diff * SPRINT_DAMAGE))), self)
					break
		
func jump() -> bool:
	if not is_on_floor():
		return false

	velocity.y = JUMP_VELOCITY
	
	return true
	
func sprint() -> bool:
	if sprinting or stamina < SPRINT_COST:
		return false

	if Vector2(velocity.x, velocity.z).length() > 0.0:
		stamina -= SPRINT_COST
		sprinting = true
		sprint_hit = false
		sprint_boost = (Vector3(last_direction.x, 0.0, last_direction.z)).normalized() * SPRINT_VELOCITY
	
	return true 

func update_health(amount: int, enemy_node: Node, setting: bool = false) -> void:
	health = clamp(amount if setting else (health + amount), 0, MAX_HEALTH)
	
	health_bar.update_health(health)
	
	if health <= 0:
		dead = true
		$Collision.disabled = true
		if "enemies_killed" in enemy_node:
			enemy_node.enemies_killed += 1
	
func die() -> void:
	print(name + " dead.")
	queue_free()
	
func update_line_of_sight() -> void:
	if dead or not (player in entities_nearby or player_targeted):
		player_seen = false
		return

	player_ray_cast.look_at(player.global_position)
	player_ray_cast.force_raycast_update()

	if player_ray_cast.is_colliding() and player_ray_cast.get_collider() == player:
		last_player_position = player.global_position
		player_seen = true
	else:
		player_ray_cast.position.y = PEEK_RAY_Y_POS
		player_ray_cast.force_raycast_update()
		
		if player_ray_cast.is_colliding() and player_ray_cast.get_collider() == player:
			last_player_position = player.global_position
			player_seen = true
			jump()
		else:
			player_seen = false
			player_targeted = false
			home_pos = Vector2(global_position.x, global_position.z)
			
		player_ray_cast.position.y = DEFAULT_RAY_Y_POS
		
func _on_area_body_entered(body: Node3D) -> void:
	if body != self and body.is_in_group("targetable"):
		entities_nearby.append(body)

func _on_area_body_exited(body: Node3D) -> void:
	entities_nearby.erase(body)
	if body == player and player_seen:
		player_targeted = true
	
func _on_stamina_regen_timer() -> void:
	if stamina < MAX_STAMINA:
		stamina = clamp(stamina + STAMINA_REGEN, 0.0, MAX_STAMINA)

func _on_idle_timer() -> void:
	still_idling = not still_idling
	idle_timer.wait_time = randf_range(MIN_IDLE_INTERVAL, MAX_IDLE_INTERVAL)
	
	var current_pos := Vector2(global_position.x, global_position.z)
	
	if not (player_seen or player_targeted) and current_pos.distance_to(home_pos) >= MAX_HOME_DISTANCE:
		var direction := home_pos - current_pos
		var angle := atan2(-direction.x, -direction.y)
		target_idle_rot = randf_range(angle - MAX_HOME_ANGLE, angle + MAX_HOME_ANGLE)
	else:
		target_idle_rot = randf_range(0, 2*PI)
	
