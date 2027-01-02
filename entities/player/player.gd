extends CharacterBody3D

@onready var spring_arm: SpringArm3D = $SpringArm
@onready var mesh: MeshInstance3D = $Mesh
@onready var task_pointer: Node3D = $TaskPointer

@onready var inventory: PanelContainer = $CanvasLayer/Inventory
@onready var inventory_list: VBoxContainer = inventory.get_node("Margins/Scroll/List")

@onready var health_bar: TextureProgressBar = $CanvasLayer/HUD/VBox/HealthUI/HealthBar
@onready var stamina_bar: TextureProgressBar = $CanvasLayer/HUD/VBox/StaminaBar
@onready var stamina_regen_timer: Timer = $CanvasLayer/HUD/VBox/StaminaBar/Regen
@onready var hunger_bar: TextureProgressBar = $CanvasLayer/HUD/VBox/HungerBar
@onready var hunger_decay_timer: Timer = $CanvasLayer/HUD/VBox/HungerBar/Decay


@onready var weapon_attachment: Node3D = mesh.get_node("WeaponAttachment")
@onready var other_attachment: Node3D = mesh.get_node("OtherAttachment")
@onready var stab_freeze: Timer = $StabFreeze

@onready var enemy_pierce_area: Area3D = $Mesh/EnemyDetection
@onready var enemy_pierce_collision: CollisionShape3D = enemy_pierce_area.get_node("Collision")

@onready var polaroid: MarginContainer = $CanvasLayer/Polaroid
@onready var picture: TextureRect = $CanvasLayer/Polaroid/Frame/Image

const ITEM_SCENE: PackedScene = preload("uid://b43l75dsi5kk0")

var SPEED: float = 8.0
const FRICTION: float = 8.0

const TURN_SPEED: float = 7.0

var JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

var SPRINT_VELOCITY: float = 4.0
const SPRINT_ACCEL: float = 17.0
var SPRINT_DAMAGE: float = 30.0
var MIN_SPRINT_DISTANCE: float = 7.5

var accum_sprint_distance: float = 0.0
var piercing: bool = false
var sprinting: bool = false
var sprint_boost: Vector3 = Vector3.ZERO
var last_direction: Vector3 = Vector3.ZERO
var sprint_hit: bool = false

@export var MAX_HEALTH: int = 9999999
var health: int = MAX_HEALTH
var dead: bool = false

var MAX_STAMINA: float = 100.0
var stamina: float = MAX_STAMINA
var STAMINA_REGEN: float = 3.0
var STAMINA_REGEN_INTERVAL: float = 0.5

var MAX_HUNGER: float = 100.0
var hunger: float = MAX_HUNGER
var HUNGER_DECAY: float = 3.0
var HUNGER_DECAY_INTERVAL: float = 2.0

var SPRINT_COST: float = 15.0

const WEAPON_DAMPEN_VEL: float = 0.5

var DEFAULT_WEAPON_SPEED: float = 17.0
const WEAPON_SPEED_VAR: float = 2.0
var WEAPON_STABBING_SPEED_MULT: float = 2.0
var WEAPON_STAB_FREEZE_DURATION: float = 0.2

const DEFAULT_WEAPON_Z_ROT: float = 0.0
const WEAPON_ANGLE_VAR: float = PI/8
const DEFAULT_WEAPON_X_ROT: float = -PI/6
const MAX_WEAPON_ROT: float = -PI/2
const WEAPON_ANGLE_THRESHOLD: float = 0.05

const MIN_WEAPON_Z_POS: float = 0.75
const DEFAULT_WEAPON_Z_POS: float = 0.0
const MAX_WEAPON_Z_POS: float = -1.0

var WEAPON_THRESHOLD: float = 0.01

var target_weapon_z_rot: float
var current_weapon_speed: float
var weapon_attacking: bool = false
var weapon_returning: bool = false
var weapon_stabbing: bool = false
var weapon_thrusting: bool = false

const POLAROID_SPEED: float = 5.0
const POLAROID_DEVELOPING_SPEED: float = 1.0
const POLAROID_DEVELOPED_POS: float = 395.0

const POLAROID_HIDDEN_POS: float = 700.0
const POLAROID_THRESHOLD: float = 0.01
const POLAROID_SHOWN_DURATION: float = 2.0

var polaroid_developing: bool = false

var enemies_hit: Array = []

var inventory_dict: Dictionary = {}
var pictures: Dictionary = {}

var equipped_weapon: String = ""
var equipped_armor: String = ""
var equipped_other: String = ""

# STATS
var enemies_killed: int = 0

func _enter_tree() -> void:
	globals.player = self
	Tasks.player = self

func _exit_tree() -> void:
	if globals.player == self:
		globals.player = null
		Tasks.player = null

func _ready() -> void:
	for enemy in NotebookEntries.enemies_list:
		pictures[enemy] = null
	
	polaroid.get_node("Timer").wait_time = POLAROID_SHOWN_DURATION
	stamina_regen_timer.wait_time = STAMINA_REGEN_INTERVAL
	hunger_decay_timer.wait_time = HUNGER_DECAY_INTERVAL
	stab_freeze.wait_time = WEAPON_STAB_FREEZE_DURATION
	
	if not equipped_weapon.is_empty() and weapon_attachment.get_child_count() < 1:
		globals.equip(self, equipped_weapon)
	refresh_inventory()

func _process(delta: float) -> void:
	if not dead:
		if Input.is_action_just_pressed("inventory"):
			inventory.visible = not inventory.visible
		
		if polaroid.position.y != POLAROID_HIDDEN_POS:
			picture.modulate.a = globals.lerpcap(picture.modulate.a, 1.0, POLAROID_DEVELOPING_SPEED * delta)
		
		if polaroid_developing:
			polaroid.position.y = globals.lerpcap(polaroid.position.y, POLAROID_DEVELOPED_POS, POLAROID_SPEED * delta)
			if polaroid.position.y != POLAROID_DEVELOPED_POS and globals.is_equal_threshold(polaroid.position.y, POLAROID_DEVELOPED_POS, POLAROID_THRESHOLD):
				polaroid.get_node("Timer").start()
		elif polaroid.position.y != POLAROID_HIDDEN_POS:
			polaroid.position.y = globals.lerpcap(polaroid.position.y, POLAROID_HIDDEN_POS, POLAROID_SPEED * delta)
			if globals.is_equal_threshold(polaroid.position.y, POLAROID_HIDDEN_POS, POLAROID_THRESHOLD):
				polaroid.position.y = POLAROID_HIDDEN_POS
				polaroid.visible = false
		
		if weapon_attacking and ((weapon_stabbing and weapon_thrusting) or (not weapon_stabbing and not weapon_returning)) and weapon_attachment.get_child_count() > 0:
			for target in weapon_attachment.get_child(0).get_node("EnemyArea").get_overlapping_bodies():
				if target.is_in_group("enemy") and target not in enemies_hit:
					enemies_hit.append(target)
					target.update_health(-Items.items[equipped_weapon]["crit" if weapon_stabbing else "atk"], self)
			
		if weapon_attacking or weapon_returning:
			weapon_attachment.rotation.x = globals.lerpcap(weapon_attachment.rotation.x, 
				DEFAULT_WEAPON_X_ROT if weapon_returning else MAX_WEAPON_ROT, current_weapon_speed * delta)
			weapon_attachment.rotation.z = globals.lerpcap(weapon_attachment.rotation.z, 
				DEFAULT_WEAPON_Z_ROT if weapon_returning else target_weapon_z_rot, current_weapon_speed * delta)
			
			if weapon_stabbing:
				var target_pos
				if weapon_returning:
					target_pos = DEFAULT_WEAPON_Z_POS
				elif weapon_thrusting:
					target_pos = MAX_WEAPON_Z_POS
				else:
					target_pos = MIN_WEAPON_Z_POS

				weapon_attachment.position.z = globals.lerpcap(weapon_attachment.position.z, 
					target_pos, current_weapon_speed * (WEAPON_STABBING_SPEED_MULT if weapon_thrusting else 1.0) * delta)

				if not weapon_thrusting and globals.is_equal_threshold(weapon_attachment.position.z, MIN_WEAPON_Z_POS, WEAPON_THRESHOLD):
					weapon_attachment.position.z = MIN_WEAPON_Z_POS
					weapon_attachment.rotation.x = MAX_WEAPON_ROT
					weapon_thrusting = true
				elif weapon_thrusting and stab_freeze.is_stopped() and globals.is_equal_threshold(weapon_attachment.position.z, MAX_WEAPON_Z_POS, WEAPON_THRESHOLD):
					weapon_attachment.position.z = MAX_WEAPON_Z_POS
					stab_freeze.start()
			else:
				weapon_attachment.position.z = globals.lerpcap(weapon_attachment.position.z, 
					DEFAULT_WEAPON_Z_POS if weapon_returning else MAX_WEAPON_Z_POS, 
					current_weapon_speed * delta)
			
				if globals.is_equal_threshold(weapon_attachment.rotation.x, MAX_WEAPON_ROT, WEAPON_THRESHOLD):
					weapon_attachment.rotation.x = MAX_WEAPON_ROT
					weapon_attachment.position.z = MAX_WEAPON_Z_POS
					weapon_returning = true
			
			if weapon_attacking and weapon_returning and weapon_attachment.rotation.x >= (DEFAULT_WEAPON_X_ROT + MAX_WEAPON_ROT)/2:
				weapon_attacking = false
			
			if weapon_returning and globals.is_equal_threshold(weapon_attachment.rotation.x, DEFAULT_WEAPON_X_ROT, WEAPON_THRESHOLD):
				weapon_attachment.rotation.x = DEFAULT_WEAPON_X_ROT
				weapon_attachment.rotation.z = DEFAULT_WEAPON_Z_ROT
				weapon_attachment.position.z = DEFAULT_WEAPON_Z_POS
				weapon_returning = false
			
func _physics_process(delta: float) -> void:
	if not dead:
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		var direction := (spring_arm.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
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
				
			if Vector2(velocity.x, velocity.z).length() > 0.0 and Input.is_action_just_pressed("sprint"):
				if stamina >= SPRINT_COST:
					stamina -= SPRINT_COST
					sprinting = true
					sprint_hit = false
					piercing = false
					accum_sprint_distance = 0.0
					if not weapon_attacking and Input.is_action_pressed("left_click"):
						piercing = true
						attack()
					stamina_bar.update_stamina(stamina)
					sprint_boost = (Vector3(last_direction.x, 0.0, last_direction.z)).normalized() * SPRINT_VELOCITY
				else:
					stamina_bar.invalidate()
		
		if sprinting:
			sprint_boost = globals.lerpcap(sprint_boost, Vector3.ZERO, SPRINT_ACCEL * delta)
			velocity += sprint_boost
			
			if (Input.is_action_pressed("left") or Input.is_action_pressed("right") 
				or Input.is_action_pressed("forward") or Input.is_action_pressed("backward")):
				
				accum_sprint_distance += velocity.length() * delta
				var collision_length = clamp(MIN_SPRINT_DISTANCE - accum_sprint_distance, 0.0, MIN_SPRINT_DISTANCE)
				enemy_pierce_collision.shape.size.z = collision_length
				enemy_pierce_collision.position.z = -collision_length / 2
			else:
				piercing = false
			
			if sprint_boost.is_zero_approx():
				sprinting = false
				piercing = false
				accum_sprint_distance = 0.0
				enemy_pierce_collision.shape.size.z = MIN_SPRINT_DISTANCE
				enemy_pierce_collision.position.z = -MIN_SPRINT_DISTANCE / 2
				sprint_boost = Vector3.ZERO
		
		if is_on_floor():
			if Input.is_action_just_pressed("jump"):
				velocity.y = JUMP_VELOCITY
		else:
			velocity += get_gravity() * delta
			
		if velocity.is_zero_approx():
			velocity = Vector3.ZERO
		
		var speed := velocity.length()
		var pre_position := global_position
		
		move_and_slide()
		
		if sprinting:
			for index in get_slide_collision_count():
				var collider = get_slide_collision(index).get_collider()
				if collider.is_in_group("enemy"):
					var diff: float = speed - collider.velocity.length()
					if not sprint_hit:
						sprint_hit = true
						if diff > 0.0:
							collider.update_health(-maxi(1, (roundi(global_position.distance_to(pre_position) * diff * SPRINT_DAMAGE))), self)
					break

func attack() -> void:
	if not equipped_weapon.is_empty() and not weapon_attacking:
		enemies_hit.clear()
		weapon_attacking = true
		weapon_returning = false
		weapon_stabbing = sprinting
		piercing = sprinting
		target_weapon_z_rot = randf_range(-WEAPON_ANGLE_VAR, WEAPON_ANGLE_VAR)
		current_weapon_speed = randf_range(DEFAULT_WEAPON_SPEED if weapon_stabbing else (DEFAULT_WEAPON_SPEED - WEAPON_SPEED_VAR), 
			DEFAULT_WEAPON_SPEED + WEAPON_SPEED_VAR)
		
func update_health(amount: int, enemy_node: Node, setting: bool = false):
	health = clamp(amount if setting else (health + amount), 0, MAX_HEALTH)
	
	health_bar.update_health(health)
	
	if health <= 0:
		dead = true
		if not equipped_weapon.is_empty():
			var weapon_node = weapon_attachment.get_node(equipped_weapon)
			weapon_node.freeze = false
			weapon_node.get_node("Collision").disabled = false
			if enemy_node != null:
				weapon_node.apply_impulse(enemy_node.last_velocity * WEAPON_DAMPEN_VEL, Vector3.ZERO)
			
func die() -> void:
	print(name + " dead.")
	
func refresh_inventory() -> void:
	var inventory_list_items = inventory_list.get_children()
	
	for item in inventory_dict:
		var index = inventory_list_items.map(func(item_node): return item_node.name).find(item)
		if index == -1:
			var new_item = ITEM_SCENE.instantiate()
			inventory_list.add_child(new_item)
			new_item.setup(item, Items.items[item], inventory_dict[item][0])
		else:
			inventory_list_items[index].update_quantity(inventory_dict[item][0])

func update_inventory(item_name: String, amount: int, setting: bool = false) -> bool:
	print(inventory_dict)
	var new_quantity = amount if setting else ((inventory_dict[item_name][0] + 
		amount) if item_name in inventory_dict else amount) 
	if new_quantity < 0:
		return false
	
	if inventory_dict.has(item_name):
		inventory_dict[item_name] = [new_quantity, false if "equip" in Items.items[item_name] else null]
		
		for child in inventory_list.get_children():
			if child.name == item_name:
				child.update_quantity(new_quantity)
				return true
	else:
		inventory_dict[item_name] = [new_quantity, false if "equip" in Items.items[item_name] else null]
		
	var new_item = ITEM_SCENE.instantiate()
	inventory_list.add_child(new_item)
	new_item.setup(item_name, Items.items[item_name], new_quantity)
	
	return true

func _on_stamina_regen_timer() -> void:
	if stamina < MAX_STAMINA:
		stamina = clamp(stamina + STAMINA_REGEN, 0.0, MAX_STAMINA)
		stamina_bar.update_stamina(stamina)

func _on_stab_freeze_timer() -> void:
	weapon_returning = true
	weapon_thrusting = false

#func _on_hunger_decay_timer() -> void:
	#
func develop_polaroid(texture: ImageTexture, detected_enemies: Array) -> void:
	polaroid_developing = true
	polaroid.get_node("Timer").stop()
	picture.modulate.a = 0.0
	polaroid.position.y = POLAROID_HIDDEN_POS
	polaroid.visible = true
	polaroid.get_node("Frame/Image").texture = texture
	
	var polaroid_message := ""
	var enemy_count := 0
	
	if not detected_enemies.is_empty():
		for detected_enemy in detected_enemies:
			if enemy_count < 2:
				polaroid_message += detected_enemy + ", "
			enemy_count += 1
			if enemy_count == 2 and detected_enemies.size() > 2:
				polaroid_message += "..."
				
			for enemy in pictures:
				if detected_enemy == enemy:
					pictures[enemy] = texture
		polaroid_message = polaroid_message.trim_suffix(", ")
	else:
		polaroid_message = "No enemies detected..."
	
	if globals.day < 8:
		polaroid_message += "\n" + "10/" + str(globals.day + 24) + "/2026"
	else:
		polaroid_message += "\n" + "11/" + str(globals.day - 7) + "/2026"
		
	#10/25, 10/26, 10/27, 10/28, 10/29, 10/30, 10/31, 
	#11/01, 11/02, 11/03, 11/04, 11/05
	
	polaroid.get_node("Frame/Label").text = polaroid_message
	
func _on_polaroid_timer() -> void:
	polaroid_developing = false
	polaroid.position.y = POLAROID_DEVELOPED_POS
