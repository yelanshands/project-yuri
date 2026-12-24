class_name Pickuppable
extends RigidBody3D

const OUTLINE_THICKNESS: float = 0.02

var outline_material: StandardMaterial3D
var item_name: String

func _ready() -> void:
	item_name = name.rstrip("0123456789")
	outline_material = StandardMaterial3D.new()
	outline_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline_material.albedo_color = Color.WHITE
	outline_material.cull_mode = BaseMaterial3D.CULL_FRONT
	outline_material.grow = true
	outline_material.grow_amount = OUTLINE_THICKNESS
	
func _process(_delta: float) -> void:
	pass

func interact(target: Node) -> void:
	if target.has_method("update_inventory"):
		target.update_inventory(item_name, 1)
	else:
		globals.use_item(item_name, target)
	queue_free()

func update_highlight(node: Node, enabled: bool) -> void:
	if node is MeshInstance3D:
		for surface_index in range(node.get_surface_override_material_count()):
			var material = node.get_active_material(surface_index)
			if material:
				if not node.get_surface_override_material(surface_index):
					material = material.duplicate()
					node.set_surface_override_material(surface_index, material)
					
				material.next_pass = outline_material if enabled else null
	
	for child in node.get_children():
		update_highlight(child, enabled)
