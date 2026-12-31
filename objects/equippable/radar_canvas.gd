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

	var player_pos := globals.player.global_position
	#var yaw := globals.player.global_rotation.y
	var player_basis_inv: Basis = globals.player.global_transform.basis.inverse()
	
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
		var norm := Vector2(local_pos.x, local_pos.z) / radar_range
		if clamp_to_edge:
			norm.x = clampf(norm.x, -1.0, 1.0)
			norm.y = clampf(norm.y, -1.0, 1.0)
		elif absf(norm.x) > 1.0 or absf(norm.y) > 1.0:
			continue
			
		var blip_pos := center + Vector2(norm.x * half_extents.x, norm.y * half_extents.y)
		draw_circle (blip_pos, 5.0, Color.RED)
	
	draw_circle (center, 5.0, Color.WHITE)
