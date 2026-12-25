class_name Pickuppable
extends RigidBody3D

const OUTLINE_THICKNESS: float = 0.05

var outline_material: StandardMaterial3D
var highlighted: bool = false
var item_name: String
var equipped: bool = false

func _ready() -> void:
	item_name = name.rstrip("0123456789")
	if not outline_material:
		outline_material = StandardMaterial3D.new()
		outline_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		outline_material.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
		outline_material.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
		outline_material.stencil_color = Color.WHITE
		outline_material.stencil_outline_thickness = OUTLINE_THICKNESS
	
func _process(_delta: float) -> void:
	pass

func interact(target: Node) -> void:
	if target.has_method("update_inventory"):
		target.update_inventory(item_name, 1)
	else:
		globals.use_item(item_name, target)
	queue_free()

func update_highlight(node: Node, enabled: bool) -> void:
	highlighted = enabled
	if node is MeshInstance3D:
		node.material_overlay = outline_material if enabled else null
		
	for child in node.get_children():
		update_highlight(child, enabled)
