extends Pickuppable

@onready var camera_3d: Camera3D = $Camera3D
@onready var inspect_node: Node3D = $InspectNode
@onready var slime_check_box: CheckBox = $FilterViewport/FilterPanel/Slime

@onready var filter_viewport: SubViewport = $FilterViewport
@onready var filter_mesh: MeshInstance3D = $FilterScreenMesh
@onready var filter_body: StaticBody3D = $FilterScreenMesh/FilterClickBody

const CAMERA_SPEED: float = 7.0
const CAMERA_THRESHOLD: float = 0.01

var zoomed: bool = false
var was_equipped: bool = false
var was_over_filter: bool = false

signal camera_loop_finished
var camera_looping: bool = false

func _physics_process(delta: float) -> void:
	var equipped := is_equipped()
	if not camera_looping:
		if is_equipped():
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
			return_camera(delta)
		
func is_equipped() -> bool:
	return globals.player != null and globals.player.equipped_other == name


func _input(event: InputEvent) -> void:
	if not camera_looping:
    if not zoomed or not is_equipped():
      clear_filter_hover()
      return
    if not (event is InputEventMouseButton or event is InputEventMouseMotion):
      return

    if event is InputEventMouseMotion and event.relative == Vector2.ZERO:
      return

    var active_camera := camera_3d if camera_3d.current else get_viewport().get_camera_3d()
    if active_camera == null:
      return

    var ray_start := active_camera.project_ray_origin(event.position)
    var ray_direction := active_camera.project_ray_normal(event.position)
    var ray_query := PhysicsRayQueryParameters3D.create(ray_start, ray_start + ray_direction * 10.0)
    ray_query.collide_with_areas = false
    ray_query.collide_with_bodies = true
    ray_query.collision_mask = 1 << 9 

    var ray_hit := get_world_3d().direct_space_state.intersect_ray(ray_query)
    if ray_hit.is_empty() or ray_hit.collider != filter_body:
      clear_filter_hover()
      return

    var hit_on_mesh_local: Vector3 = filter_mesh.to_local(ray_hit.position)
    var mesh_dimensions := Vector2(1.0, 1.0)
    if filter_mesh.mesh is QuadMesh:
      mesh_dimensions = (filter_mesh.mesh as QuadMesh).size

    var percent_x := (hit_on_mesh_local.x / mesh_dimensions.x) + 0.5
    var percent_y := 0.5 - (hit_on_mesh_local.y / mesh_dimensions.y)
    if percent_x < 0.0 or percent_x > 1.0 or percent_y < 0.0 or percent_y > 1.0:
      clear_filter_hover()
      return

    var viewport_event := event.duplicate() as InputEventMouse
    if viewport_event == null:
      return
    viewport_event.position = Vector2(
      percent_x * filter_viewport.size.x,
      percent_y * filter_viewport.size.y
    )

    viewport_event.global_position = viewport_event.position
    if viewport_event is InputEventMouseButton:
      viewport_event.canceled = false
    was_over_filter = true
    filter_viewport.push_input(viewport_event)

func clear_filter_hover() -> void:
	filter_viewport.gui_release_focus()
	var panel := filter_viewport.get_node_or_null("FilterPanel")
	if panel != null and panel.has_method("clear_hover"):
		panel.clear_hover()
	if not was_over_filter:
		return
	was_over_filter = false
	var exit_event := InputEventMouseMotion.new()
	exit_event.position = Vector2(-1, -1)
	exit_event.global_position = exit_event.position
	filter_viewport.push_input(exit_event)

func return_camera(delta: float) -> bool:
	camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
	camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
	camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
	if globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD) and globals.is_equal_threshold_vector(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_THRESHOLD):
		snap_return_camera()
		return true
		
	return false
		
func snap_return_camera() -> void:
	if is_inside_tree():
		camera_3d.global_position = globals.camera.global_position
		camera_3d.global_rotation = globals.camera.global_rotation
		camera_3d.fov = globals.camera.fov
		print(globals.camera.is_current(), " ", name)
		if globals.camera.is_current():
			globals.camera.current = true
			camera_3d.current = false
		camera_loop_finished.emit()
		
func return_camera_loop() -> void:
	var returned := false
	camera_3d.top_level = true
	
	camera_looping = true
	while not returned:
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		returned = return_camera(delta)
	camera_looping = false
	
	camera_loop_finished.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if is_instance_valid(globals.camera):
			globals.camera.current = true
		snap_return_camera()
		camera_loop_finished.emit()
