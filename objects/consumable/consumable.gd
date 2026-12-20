extends RigidBody3D

var item_name: String = "Consumable"

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func interact(target: Node) -> void:
	if target.has_method("update_inventory"):
		target.update_inventory(item_name, 1)
	else:
		globals.use_item(item_name, target)
	queue_free()
