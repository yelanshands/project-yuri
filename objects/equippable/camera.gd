extends Pickuppable

@onready var camera_3d: Camera3D = $Camera3D

const CAMERA_SPEED: float = 0.6
const CAMERA_THRESHOLD: float = 0.05

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("right_click"):
		camera_3d.global_position = globals.camera.global_position
		camera_3d.global_rotation = globals.camera.global_rotation
		camera_3d.fov = globals.camera.fov
		globals.camera.current = false
	
	if Input.is_action_pressed("right_click"):
		camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
		camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
		camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)

	if Input.is_action_just_released("right_click"):
		camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
		camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
		camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
		take_picture()
		
		if globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD) and globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD):
			camera_3d.global_position = globals.camera.global_position
			camera_3d.global_rotation = globals.camera.global_rotation
			camera_3d.fov = globals.camera.fov
			globals.camera.current = true

func take_picture() -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	
	var screen_size := image.get_size()
	var side := mini(screen_size.x, screen_size.y)
	var top_left := Vector2i((screen_size.x - side) / 2, (screen_size.y - side) / 2)
	
	image = image.get_region(Rect2i(top_left, Vector2i(side, side)))
	globals.player.health_bar.texture_progress = ImageTexture.create_from_image(image)
	
	return ImageTexture.create_from_image(image)
