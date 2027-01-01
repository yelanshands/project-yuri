extends Pickuppable

@onready var pivot_paper_1: Node3D = $PivotPaper1
@onready var pivot_paper_2: Node3D = $PivotPaper2
@onready var pivot_paper_3: Node3D = $PivotPaper3
@onready var pivot_cover: Node3D = $PivotCover

@onready var camera_3d: Camera3D = $Camera3D
@onready var inspect_node: Node3D = $InspectNode

const CAMERA_SPEED: float = 7.0
const CAMERA_THRESHOLD: float = 0.01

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

@onready var page_pivots: Array[Node3D] = [
	pivot_paper_1, 
	pivot_paper_2, 
	pivot_paper_3
]
@onready var page_labels: Array[Label3D] = [
	$PivotPaper1/PageText1,
	$PivotPaper1/PageText2, 
	$PivotPaper2/PageText3, 
	$PivotPaper2/PageText4, 
	$PivotPaper3/PageText5, 
	$PivotPaper3/PageText6
] 

@onready var page_images: Array[Sprite3D] = [
	$PivotPaper1/PageText1/PageImage1,
	$PivotPaper1/PageText2/PageImage2, 
	$PivotPaper2/PageText3/PageImage3, 
	$PivotPaper2/PageText4/PageImage4, 
	$PivotPaper3/PageText5/PageImage5, 
	$PivotPaper3/PageText6/PageImage6
] 

var opened: bool = false
var page: int = 0

signal camera_loop_finished
var camera_looping: bool = false

func _physics_process(delta: float) -> void:
	if not camera_looping:
		if globals.player.equipped_other == name:
			if Input.is_action_just_pressed("right_click"):
				opened = not opened
				page = 0
				if opened:
					camera_3d.global_position = globals.camera.global_position
					camera_3d.global_rotation = globals.camera.global_rotation
					camera_3d.fov = globals.camera.fov
					camera_3d.top_level = false
					globals.camera.current = false
					camera_3d.current = true
					generate_page_text(0)
				else:
					camera_3d.top_level = true
		elif opened:
			opened = false
		
		if opened:
			if globals.player.equipped_other == name:
				if Input.is_action_just_pressed("left_click"):
					var mouse_x: float = get_viewport().get_mouse_position().x
					var screen_mid: float = get_viewport().get_visible_rect().size.x / 2.0
					if mouse_x > screen_mid:
						page = clamp(page + 1, 0, page_pivots.size())
					else:
						page = clamp(page - 1, 0, page_pivots.size())
						
					if page == 0:
						generate_page_text(page)
					if page == page_pivots.size():
						generate_page_text(page * 2 - 1)
					else:
						generate_page_text(page * 2 - 1)
						generate_page_text(page * 2)
						
			for num in range(page_pivots.size()):
				var target: float = CLOSE_ANGLE
				if num < page:
					target = OPEN_ANGLE
				page_pivots[num].rotation.z = globals.lerpcap(page_pivots[num].rotation.z, target, PAPER_1_OPENING_SPEED, true)
			
			pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, OPEN_ANGLE, COVER_OPENING_SPEED, true)

			camera_3d.global_position = globals.lerpcap(camera_3d.global_position, inspect_node.global_position, CAMERA_SPEED * delta)
			camera_3d.global_rotation.x = globals.lerpcap(camera_3d.global_rotation.x, OPEN_CAMERA_ROT, CAMERA_SPEED * delta)
			camera_3d.global_rotation.y = globals.lerpcap(camera_3d.global_rotation.y, globals.player.other_attachment.global_rotation.y, CAMERA_SPEED * delta)
			camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
		
		elif not opened or globals.player.equipped_other != name:
			return_camera(delta)
		
		for label in range(page_pivots.size() + 1):
			var left_node = page_labels[label * 2 - 1] if label * 2 - 1 >= 0 else null
			var right_node = page_labels[label * 2] if label * 2 < page_labels.size() else null

			if left_node != null:
				left_node.visible = left_node.modulate.a > 0.02
				if label == page:
					left_node.modulate.a = move_toward(left_node.modulate.a, 1.0, 18.0 * delta)
				elif left_node.visible:
					left_node.modulate.a = move_toward(left_node.modulate.a, 0.0, 1.0 * delta)
			if right_node != null:
				right_node.visible = right_node.modulate.a > 0.02
				if label == page:
					right_node.modulate.a = move_toward(right_node.modulate.a, 1.0, 18.0 * delta)
				elif right_node.visible:
					right_node.modulate.a = move_toward(right_node.modulate.a, 0.0, 1.0 * delta)

func generate_page_text(num: int) -> void:
	if num >= NotebookEntries.enemies_list.size():
		page_labels[num].text = ""
		return
		
	var entry_name: String = NotebookEntries.enemies_list[num]
	var entry_text: String = entry_name
	var enemy: Dictionary = NotebookEntries.enemies[entry_name]
	for attribute in enemy:
		if attribute == "Tracker Color":
			continue
			
		var value = enemy[attribute]
			
		if value is Array:
			entry_text += "\n" + attribute + ": " 
			for item in value:
				entry_text += "\n > " + item 
		elif value is Dictionary:
			entry_text += "\n" + attribute + ": " 
			for item in value:
				entry_text += "\n > " + item + " x" + str(value[item])
		else:
			entry_text += "\n" + attribute + ": " +str(value)
			
	page_labels[num].text = entry_text
	page_images[num].texture = globals.player.pictures[entry_name]

func return_camera(delta: float) -> bool:
	pivot_paper_1.rotation.z = globals.lerpcap(pivot_paper_1.rotation.z, CLOSE_ANGLE, PAPER_1_CLOSING_SPEED, true)
	pivot_paper_2.rotation.z = globals.lerpcap(pivot_paper_2.rotation.z, CLOSE_ANGLE, PAPER_2_CLOSING_SPEED, true)
	pivot_paper_3.rotation.z = globals.lerpcap(pivot_paper_3.rotation.z, CLOSE_ANGLE, PAPER_2_CLOSING_SPEED, true)
	pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, CLOSE_ANGLE, COVER_CLOSING_SPEED, true)

	camera_3d.global_position = globals.lerpcap(camera_3d.global_position, globals.camera.global_position, CAMERA_SPEED * delta)
	camera_3d.global_rotation = globals.lerpcap(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_SPEED * delta)
	camera_3d.fov = globals.lerpcap(camera_3d.fov, globals.camera.fov, CAMERA_SPEED * delta)
	
	if globals.is_equal_threshold(pivot_cover.rotation.z, CLOSE_ANGLE, CAMERA_THRESHOLD) and globals.is_equal_threshold_vector(camera_3d.global_position, globals.camera.global_position, CAMERA_THRESHOLD) and globals.is_equal_threshold_vector(camera_3d.global_rotation, globals.camera.global_rotation, CAMERA_THRESHOLD):
		snap_return_camera()
		return false
		
	return true
		
func snap_return_camera() -> void:
	if is_inside_tree() and (camera_3d.is_current()):
		camera_3d.global_position = globals.camera.global_position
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
