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
	
	var blips_to_draw: Array[Dictionary] = []
	
	for node in candidates:
		if not (node is Node3D) or node == globals.player:
			continue
		if "dead" in node and node.dead:
			continue
		var enemy_type: String = node.enemy_type if ("enemy_type" in node) else ""
		if not enemy_type.is_empty() and disabled_enemy_types.has(enemy_type):
			continue
		var enemy := node as Node3D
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
		var blip_color := _get_enemy_blip_color(enemy)
		blips_to_draw.append({"pos": blip_pos, "color": blip_color})
	
	var arrow_size := 14.0
	var arrow_rot := PI * 0.5
	var tip := center + Vector2(0.0, -arrow_size).rotated(arrow_rot)
	var right_wing := center + Vector2(arrow_size * 0.75, arrow_size * 0.85).rotated(arrow_rot)
	var left_wing := center + Vector2(-arrow_size * 0.75, arrow_size * 0.85).rotated(arrow_rot)
	draw_polygon(PackedVector2Array([tip, right_wing, left_wing]), PackedColorArray([Color.WHITE]))

	for blip in blips_to_draw:
		draw_circle(blip.pos, 5.0, blip.color)

func _get_enemy_blip_color(node: Node3D) -> Color:
	if not ("enemy_type" in node):
		return Color.RED
	
	var enemy_type: String = node.enemy_type
	if enemy_type.is_empty():
		return Color.RED
	
	var entries := get_node_or_null("/root/NotebookEntries")
	if entries == null:
		entries == get_node_or_null("/rool/NotebookEntries")
	if entries == null or not entries.enemies.has(enemy_type):
		return Color.RED
		
	return entries.enemies[enemy_type].get("Tracker Color", Color.RED)

var disabled_enemy_types: Dictionary = {}

func set_enemy_type_enabled(enemy_type: String, enabled: bool) -> void:
	if enabled:
		disabled_enemy_types.erase(enemy_type)
	else:
		disabled_enemy_types[enemy_type] = true
	queue_redraw()
