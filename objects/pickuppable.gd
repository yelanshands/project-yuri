class_name Pickuppable
extends RigidBody3D

const OUTLINE_THICKNESS: float = 0.015
const THICK_OUTLINE_THICKNESS: float = 0.06

var outline_material: StandardMaterial3D
var thick_outline_material: StandardMaterial3D
var highlighted: bool = false
var item_name: String
var equipped: bool = false
var single_child: bool = false

func _ready() -> void:
	item_name = name.rstrip("0123456789")
	outline_material = create_outline_material(OUTLINE_THICKNESS)
	thick_outline_material = create_outline_material(THICK_OUTLINE_THICKNESS)
	single_child = find_children("*", "MeshInstance3D", true, false).size() == 1

func _process(_delta: float) -> void:
	pass

func interact(target: Node) -> void:
	if target.has_method("update_inventory"):
		target.update_inventory(item_name, 1)
	else:
		Items.use_item(item_name, target)
	queue_free()

func update_highlight(node: Node, enabled: bool) -> void:
	highlighted = enabled
	if node is GeometryInstance3D:
		if not enabled:
			node.material_overlay = null
		elif single_child:
			node.material_overlay = thick_outline_material
		else:
			print(node, "  ", single_child)
			node.material_overlay = outline_material
		
	for child in node.get_children():
		update_highlight(child, enabled)

func create_outline_material(thickness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	material.stencil_mode = BaseMaterial3D.STENCIL_MODE_OUTLINE
	material.stencil_color = Color.WHITE
	material.stencil_outline_thickness = thickness
	return material
		
