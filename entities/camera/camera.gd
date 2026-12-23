extends Camera3D

@onready var player: CharacterBody3D = globals.player
@onready var spring_arm: Node3D = player.get_node("SpringArm")
@onready var tracker: Node3D = spring_arm.get_node("Tracker")

const SPRINT_FOV: float = 85.0
const DEFAULT_FOV: float = 75.0
const FOV_CHANGE: float = 4.0

const TRACKING_SPEED: float = 8.0

const RANGE: float = 16.7

const MIN_ZOOM: float = 2.0
const MAX_ZOOM: float = 10.0
const ZOOM_INCREMENTS: float = 0.25

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	var from := project_ray_origin(mouse_pos)
	var to := from + project_ray_normal(mouse_pos) * RANGE

	if Input.is_action_just_pressed("left_click"):
		var space_state := get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(from, to)
		var result := space_state.intersect_ray(query)
	
		if result:
			print(result.collider)
			if result.collider.has_method("interact"):
				get_viewport().set_input_as_handled()
				result.collider.interact(player)
			else:
				player.attack()
		else:
				player.attack()
	
	if globals.player.sprinting:
		fov = globals.lerpcap(fov, SPRINT_FOV, FOV_CHANGE * delta)
	elif not is_equal_approx(fov, DEFAULT_FOV):
		fov = globals.lerpcap(fov, DEFAULT_FOV, FOV_CHANGE * delta)

func _physics_process(delta: float) -> void:
	global_position = globals.lerpcap(global_position, tracker.global_position, TRACKING_SPEED * delta)
	global_rotation = globals.lerpcap(global_rotation, tracker.global_rotation, TRACKING_SPEED * delta, true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_in"):
		spring_arm.spring_length = clamp(spring_arm.spring_length - ZOOM_INCREMENTS, MIN_ZOOM, MAX_ZOOM)
	if event.is_action_pressed("zoom_out"):
		spring_arm.spring_length = clamp(spring_arm.spring_length + ZOOM_INCREMENTS, MIN_ZOOM, MAX_ZOOM)
	
