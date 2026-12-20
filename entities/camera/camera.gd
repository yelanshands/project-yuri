extends Camera3D

@onready var player: CharacterBody3D = globals.player
@onready var tracker: Node3D = player.get_node("SpringArm/Tracker")

const SPRINT_FOV: float = 85.0
const DEFAULT_FOV: float = 75.0
const FOV_CHANGE: float = 4.0

const TRACKING_SPEED: float = 8.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if globals.player.sprinting:
		fov = globals.lerpcap(fov, SPRINT_FOV, FOV_CHANGE * delta)
	elif not is_equal_approx(fov, DEFAULT_FOV):
		fov = globals.lerpcap(fov, DEFAULT_FOV, FOV_CHANGE * delta)

func _physics_process(delta: float) -> void:
	global_position = globals.lerpcap(global_position, tracker.global_position, TRACKING_SPEED * delta)
	global_rotation = globals.lerpcap(global_rotation, tracker.global_rotation, TRACKING_SPEED * delta, true)
