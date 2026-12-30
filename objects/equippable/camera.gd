extends Pickuppable

@onready var camera_3d: Camera3D = $CameraNode/SpringArm/Camera3D

const CAMERA_SPEED: float = 5.0
const CAMERA_THRESHOLD: float = 0.005
const ZOOM_FOV: float = 120.0

var mouse_pos: Vector2
var target_rot: Vector3

func _physics_process(delta: float) -> void:
	if globals.player.equipped_other == name:
		if Input.is_action_just_released("right_click"):
			await take_picture()
			if mouse_pos:
				Input.warp_mouse(mouse_pos)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
		if Input.is_action_just_pressed("right_click"):
			mouse_pos = get_viewport().get_mouse_position()
			var from := globals.camera.project_ray_origin(mouse_pos)
			var target_pos = from + globals.camera.project_ray_normal(mouse_pos) * 10.0
			target_rot = globals.camera.global_transform.looking_at(target_pos).basis.get_euler()
			
			camera_3d.global_position = globals.camera.global_position + globals.camera.project_ray_normal(mouse_pos) * 10.0
			camera_3d.global_rotation = globals.camera.global_rotation
			camera_3d.fov = globals.camera.fov
			globals.camera.current = false
			camera_3d.current = true
		
		if Input.is_action_pressed("right_click") and target_rot:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			camera_3d.global_position = globals.camera.global_position + globals.camera.project_ray_normal(mouse_pos) * 10.0
			camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, target_rot, CAMERA_SPEED * delta)
			camera_3d.fov = globals.lerpcap(camera_3d.fov, ZOOM_FOV, CAMERA_SPEED * delta)
			
		elif camera_3d.current:
			return_camera(delta)
	elif camera_3d.current:
		return_camera(delta)
				

func take_picture() -> ImageTexture:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	
	var screen_size := image.get_size()
	var side := mini(screen_size.x, screen_size.y)
	var top_left := Vector2i((screen_size.x - side) / 2, (screen_size.y - side) / 2)
	
	image = image.get_region(Rect2i(top_left, Vector2i(side, side)))
	globals.player.picture.texture = ImageTexture.create_from_image(image)
	
	return ImageTexture.create_from_image(image)

func return_camera(delta: float) -> void:
	camera_3d.global_position = globals.camera.global_position
	camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
	camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
	
	if globals.is_equal_threshold_vector(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_THRESHOLD):
		camera_3d.global_rotation = globals.camera.global_rotation
		camera_3d.fov = globals.camera.fov
		if camera_3d.current:
			globals.camera.current = true
			camera_3d.current = false

	
