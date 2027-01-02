extends Pickuppable

@onready var camera_3d: Camera3D = $CameraNode/Camera3D
@onready var area_3d: Area3D = $CameraNode/Camera3D/Area3D
@onready var vignette: Node2D = $CameraNode/Camera3D/CanvasLayer/SubViewportContainer/SubViewport/Vignette

@onready var top_left: Node3D = $CameraNode/Camera3D/Area3D/CollisionShape3D/top_left
@onready var bot_right: Node3D = $CameraNode/Camera3D/Area3D/CollisionShape3D/bot_right

@onready var left: ColorRect = vignette.get_node("Left")
@onready var right: ColorRect = vignette.get_node("Right")
@onready var top: ColorRect = vignette.get_node("Top")
@onready var bottom: ColorRect = vignette.get_node("Bottom")

const CAMERA_SPEED: float = 5.0
const CAMERA_THRESHOLD: float = 0.005
const ZOOM_FOV: float = 30.0
const PICTURE_SIZE: int = 460
const CAMERA_RANGE: float = 50.0
const NOTEBOOK_PICTURE_SCALE: float = 0.5

var mouse_pos: Vector2
var target_rot: Vector3

signal camera_loop_finished
var camera_looping: bool = false

func _physics_process(delta: float) -> void:
	if not camera_looping:
		if globals.player.equipped_other == name:
			if Input.is_action_just_released("right_click"):
				await take_picture()
				if mouse_pos != null:
					get_viewport().warp_mouse(mouse_pos)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				target_rot = Vector3.ZERO
			
			if Input.is_action_just_pressed("right_click"):
				mouse_pos = get_viewport().get_mouse_position()
				
				var from := globals.camera.project_ray_origin(mouse_pos)
				var target_pos = from + globals.camera.project_ray_normal(mouse_pos) * 1.0
				target_rot = globals.camera.global_transform.looking_at(target_pos).basis.get_euler()
				
				camera_3d.global_position = globals.camera.global_position + globals.camera.project_ray_normal(mouse_pos) * 1.0
				camera_3d.global_rotation = globals.camera.global_rotation
				camera_3d.fov = globals.camera.fov
				globals.camera.current = false
				camera_3d.current = true
			
			if Input.is_action_pressed("right_click") and target_rot:
				var top_left_pos = camera_3d.unproject_position(top_left.global_position)
				left.size.x = top_left_pos.x
				right.size.x = top_left_pos.x
				right.position.x = 1152 - top_left_pos.x
				top.size.y = top_left_pos.y
				bottom.size.y = top_left_pos.y
				bottom.position.y = 648 - top_left_pos.y
				
				if not vignette.visible:
					vignette.visible = true
				
				Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
				camera_3d.global_position = globals.camera.global_position + globals.camera.project_ray_normal(mouse_pos) * 1.0
				camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, target_rot, CAMERA_SPEED * delta)
				camera_3d.fov = globals.lerpcap(camera_3d.fov, ZOOM_FOV, CAMERA_SPEED * delta)
				
			elif camera_3d.current:
				return_camera(delta)
		elif camera_3d.current:
			return_camera(delta)
				
	if not Input.is_action_pressed("right_click") and vignette.visible:
		vignette.visible = false

func take_picture() -> ImageTexture:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	
	var screen_size := get_viewport().get_visible_rect().size
	var top_left_pos := camera_3d.unproject_position(top_left.global_position)
	var bot_right_pos := camera_3d.unproject_position(bot_right.global_position)
	
	var image_size := image.get_size()
	var scale_x := float(image_size.x) / maxf(screen_size.x, 1.0)
	var scale_y := float(image_size.y) / maxf(screen_size.y, 1.0)
	var crop_pos := Vector2i(
		clampi(roundi(top_left_pos.x * scale_x), 0, maxi(image_size.x, 0)),
		clampi(roundi(top_left_pos.y * scale_y), 0, maxi(image_size.y, 0))
	)
	var crop_size := Vector2i(
		mini(roundi(PICTURE_SIZE * scale_x), image_size.x - crop_pos.x),
		mini(roundi(PICTURE_SIZE * scale_y), image_size.y - crop_pos.y)
	)
	
	var cropped := image.get_region(Rect2i(crop_pos, crop_size))
	cropped.resize(PICTURE_SIZE * NOTEBOOK_PICTURE_SCALE, PICTURE_SIZE * NOTEBOOK_PICTURE_SCALE, Image.INTERPOLATE_LANCZOS)
	
	var texture := ImageTexture.create_from_image(cropped)
	
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	
	var from := camera_3d.global_position
	query.from = from
	query.collision_mask = 1 << 2
	
	var detected_enemies := []
	
	for x in range(top_left_pos.x, bot_right_pos.x + 1, (bot_right_pos.x - top_left_pos.x) / 100.0):
		for y in range(top_left_pos.y, bot_right_pos.y + 1, (bot_right_pos.y - top_left_pos.y) / 100.0):
			query.to = from + camera_3d.project_ray_normal(Vector2(top_left_pos.x + x, top_left_pos.y + y)) * CAMERA_RANGE
			var result := space_state.intersect_ray(query)
			if result:
				if "enemy_type" in result.collider:
					var collided = result.collider.enemy_type
					if collided not in detected_enemies and collided in NotebookEntries.enemies_list:
						detected_enemies.append(collided)
	
	globals.player.develop_polaroid(texture, detected_enemies)
	
	return texture

func return_camera(delta: float) -> bool:
	camera_3d.global_position = globals.camera.global_position
	camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
	camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
	
	if globals.is_equal_threshold_vector(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_THRESHOLD):
		snap_return_camera()
		return false
		
	return true
		
func snap_return_camera() -> void:
	if is_inside_tree() and (camera_3d.is_current()):
		camera_3d.global_rotation = globals.camera.global_rotation
		camera_3d.fov = globals.camera.fov
		globals.camera.make_current()
		camera_looping = false
		camera_loop_finished.emit()
		
func return_camera_loop() -> void:
	camera_3d.top_level = true
	
	camera_looping = true
	while camera_3d.is_current() and camera_looping:
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		camera_looping = return_camera(delta)
	camera_looping = false
	
	camera_loop_finished.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if is_instance_valid(camera_3d) and camera_3d.is_current():
			if is_instance_valid(globals.camera):
				globals.camera.make_current()
			
		camera_looping = false
		camera_loop_finished.emit()
