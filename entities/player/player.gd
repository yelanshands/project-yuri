extends CharacterBody3D

@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var spring_arm: SpringArm3D = $SpringArm3D

const SPEED: float = 8.0
const FRICTION: float = 8.0

const JUMP_VELOCITY: float = 5.0
const VELOCITY_CHANGE: float = 5.0

const SPRINT_VELOCITY: float = 1.5
const SPRINT_FOV: float = 85.0
const DEFAULT_FOV: float = 75.0
const FOV_CHANGE: float = 4.0

var sprint_boost: float = 0.0

func _enter_tree() -> void:
	globals.player = self

func _exit_tree() -> void:
	if globals.player == self:
		globals.player = null

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var sprinting := Input.is_action_pressed("sprint")
	
	if sprinting and input_dir:
		camera.fov = globals.lerpcap(camera.fov, SPRINT_FOV, FOV_CHANGE * delta)
	elif camera.fov != DEFAULT_FOV:
		camera.fov = globals.lerpcap(camera.fov, DEFAULT_FOV, FOV_CHANGE * delta)
		
	if direction:
		velocity.x = globals.lerpcap(velocity.x, direction.x * SPEED * 
			(SPRINT_VELOCITY if sprinting else 1), VELOCITY_CHANGE * delta)
		velocity.z = globals.lerpcap(velocity.z, direction.z * SPEED * 
			(SPRINT_VELOCITY if sprinting else 1), VELOCITY_CHANGE * delta)
	elif is_on_floor():
		velocity.x = globals.lerpcap(velocity.x, 0.0, FRICTION * delta)
		velocity.z = globals.lerpcap(velocity.z, 0.0, FRICTION * delta)
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	print(velocity, Input.is_action_pressed("sprint"), sprinting)
	
	move_and_slide()
