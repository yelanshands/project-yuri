extends Pickuppable

@onready var pivot_paper_1: Node3D = $PivotPaper1
@onready var pivot_paper_2: Node3D = $PivotPaper2
@onready var pivot_paper_3: Node3D = $PivotPaper3
@onready var pivot_cover: Node3D = $PivotCover

@onready var camera_3d: Camera3D = $Camera3D
@onready var inspect_node: Node3D = $InspectNode

const CAMERA_SPEED: float = 5.0
const CAMERA_THRESHOLD: float = 0.005

const COVER_OPENING_SPEED: float = 0.1
const PAPER_1_OPENING_SPEED: float = 0.05
const PAPER_2_OPENING_SPEED: float = 0.035
const COVER_CLOSING_SPEED: float = 0.035
const PAPER_1_CLOSING_SPEED: float = 0.05
const PAPER_2_CLOSING_SPEED: float = 0.1



const OPEN_ANGLE: float = deg_to_rad(179.9)
const CLOSE_ANGLE: float = deg_to_rad(0.0)
const OPEN_CAMERA_ROT: float = deg_to_rad(-90.0)
const DEFAULT_CAMERA_ROT: float = deg_to_rad(-40.0)

var opened: bool = false

func _process(delta: float) -> void:
	if globals.player.equipped_other == name and Input.is_action_just_pressed("right_click"):
		opened = not opened
		if opened:
			#camera_3d.global_position = globals.camera.global_position
			#camera_3d.global_rotation = globals.camera.global_rotation
			#camera_3d.fov = globals.camera.fov
			#globals.camera.current = false
			#camera_3d.current = true
			camera_3d.global_position = globals.camera.global_position
			camera_3d.global_rotation = globals.camera.global_rotation
			camera_3d.fov = globals.camera.fov
			camera_3d.make_current()
		else:
			#camera_3d.current = false
			#globals.camera.current = true
			globals.camera.make_current()
		#print  ("opened:", opened, " | cam3d:", camera_3d.current, "| main:", globals.camera.current)

	if opened:
		pivot_paper_1.rotation.z = globals.lerpcap(pivot_paper_1.rotation.z, OPEN_ANGLE, PAPER_1_OPENING_SPEED, true)
		pivot_paper_2.rotation.z = globals.lerpcap(pivot_paper_2.rotation.z, OPEN_ANGLE, PAPER_2_OPENING_SPEED, true)
		pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, OPEN_ANGLE, COVER_OPENING_SPEED, true)
		
		camera_3d.global_position = globals.lerpcap(camera_3d.global_position, inspect_node.global_position, CAMERA_SPEED * delta)
		camera_3d.global_rotation.x = globals.lerpcap(camera_3d.global_rotation.x, OPEN_CAMERA_ROT, CAMERA_SPEED * delta)
		camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
	
	else: 
		pivot_paper_1.rotation.z = globals.lerpcap(pivot_paper_1.rotation.z, CLOSE_ANGLE, PAPER_1_CLOSING_SPEED, true)
		pivot_paper_2.rotation.z = globals.lerpcap(pivot_paper_2.rotation.z, CLOSE_ANGLE, PAPER_2_CLOSING_SPEED, true)
		pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, CLOSE_ANGLE, COVER_CLOSING_SPEED, true)
		
		#camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
		#camera_3d.global_rotation.x = globals.lerpcap(camera_3d.global_rotation.x, DEFAULT_CAMERA_ROT, CAMERA_SPEED * delta)
		#camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
		
		if globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD):
			#camera_3d.global_position = globals.camera.global_position
			#camera_3d.global_rotation = globals.camera.global_rotation
			#camera_3d.fov = globals.camera.fov
			#camera_3d.current = false
			#globals.camera.current = true
			camera_3d.global_position = globals.camera.global_position
			camera_3d.global_rotation = globals.camera.global_rotation
			camera_3d.fov = globals.camera.fov
			globals.camera.make_current()
