extends Control

@export var radar_range: float = 40.0
@export var enemy_group: StringName = &"enemies"
@export var clamp_to_edge: bool = true



func _process(_delta: float) -> void:
	queue_redraw()
	
func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var center := rect.size * 0.5
	var half_extents := rect.size * 0.46
	draw_rect(rect, Color(0.04, 0.10, 0.06, 1.0), true)
	draw_rect(rect.grow(-2.0), Color(0.2, 0.9, 0.4, 0.7), false, 2.0)
	draw_line(Vector2(center.x, 0.0), Vector2(center.x, size.y), Color(0.2, 0.9, 0.4, 0.2), 1.0)
	draw_line(Vector2(0.0, center.y), Vector2(size.x, center.y), Color(0.2, 0.9, 0.4, 0.2), 1.0)
	draw_rect(Rect2(center - half_extents * 0.5, half_extents), Color(0.2, 0.9, 0.4, 0.15), false, 1.0)
	
	if globals.player == null:
		draw_circle(center, 5.0, Color.WHITE)
		return

	
	#var yaw := globals.player.global_rotation.y
	var cam := get_viewport().get_camera_3d()
	var basis_src: Basis = cam.global_transform.basis if cam != null else globals.player.mesh.global_transform.basis
	var view_basis_inv: Basis = (cam.global_transform.basis if cam != null else globals.player.mesh.global_transform.basis).inverse()
	var player_basis_inv: Basis = globals.player.mesh.global_transform.basis.inverse()
	var player_pos := globals.player.global_position
	var facing_basis = globals.player.mesh.global_transform.basis
	var forward = -facing_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right = facing_basis.x
	right.y = 0.0
	right = right.normalized()
	
	var candidates: Array = get_tree().get_nodes_in_group(&"targetable")


	if candidates.is_empty() and enemy_group != &"targetable":
		candidates = get_tree().get_nodes_in_group(enemy_group)
	
	for node in candidates:
		if not (node is Node3D) or node == globals.player:
			continue
		if "dead" in node and node.dead:
			continue
		var enemy := node as Node3D
		#var rotated := Vector2(offset.x, offset.z).rotated(yaw)
		var local_pos: Vector3 = player_basis_inv * (enemy.global_position - player_pos)
		#var norm := Vector2(local_pos.x, local_pos.z) / radar_range
		#var delta_pos: Vector3 = enemy.global_position - player_pos
		#delta_pos.y = 0.0
		#var radar_xy := Vector2(delta_pos.dot(right), delta_pos.dot(forward))
		#var norm := radar_xy / radar_range
		var delta := enemy.global_position - player_pos
		delta.y = 0.0
		var norm := Vector2(delta.dot(right), -delta.dot(forward)) / radar_range
		norm = norm.rotated(PI * 0.5)
		if clamp_to_edge:
			norm.x = clampf(norm.x, -1.0, 1.0)
			norm.y = clampf(norm.y, -1.0, 1.0)
		elif absf(norm.x) > 1.0 or absf(norm.y) > 1.0:
			continue
		
		var blip_scale := minf(half_extents.x, half_extents.y)
		var blip_pos := center + norm * blip_scale
		draw_circle(blip_pos, 5.0, Color.RED)
	
	var mesh_forward: Vector3 = -globals.player.mesh.global_transform.basis.z
	var arrow_angle := atan2(mesh_forward.x, -mesh_forward.z) + PI * 0.5
	var arrow_size := 14.0

	var tip := center + Vector2(0.0, -arrow_size)
	var right_wing := center + Vector2(arrow_size * 0.75, arrow_size * 0.85)
	var left_wing := center + Vector2(-arrow_size * 0.75, arrow_size * 0.85)
	draw_polygon(PackedVector2Array([tip, right_wing, left_wing]), PackedColorArray([Color.WHITE]))
