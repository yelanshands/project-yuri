extends Pickuppable

@onready var camera_3d: Camera3D = $Camera3D
@onready var inspect_node: Node3D = $InspectNode

const CAMERA_SPEED: float = 7.0
const CAMERA_THRESHOLD: float = 0.01

var zoomed: bool = false

func _physics_process(delta: float) -> void:
	if _is_equipped():
		if Input.is_action_just_pressed("right_click"):
			zoomed = not zoomed
			if zoomed:
				camera_3d.top_level = false
				camera_3d.global_position = globals.camera.global_position
				camera_3d.global_rotation = globals.camera.global_rotation
				camera_3d.fov = globals.camera.fov
				globals.camera.current = false
				camera_3d.current = true
			else:
				camera_3d.top_level = true
	elif zoomed:
		zoomed = false
		
	if zoomed:
		camera_3d.top_level = false
		camera_3d.global_position = globals.lerpcap(camera_3d.global_position, inspect_node.global_position, CAMERA_SPEED * delta)
		camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, inspect_node.global_rotation, CAMERA_SPEED * delta)
	
	elif camera_3d.current:
		camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
		camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
		camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
		if globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD) and globals.is_equal_threshold_vector(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_THRESHOLD):
			camera_3d.global_position = globals.camera.global_position
			camera_3d.global_rotation = globals.camera.global_rotation
			globals.camera.current = true
			camera_3d.current = false
		
func _is_equipped() -> bool:
	return globals.player != null and globals.player.equipped_other == name
