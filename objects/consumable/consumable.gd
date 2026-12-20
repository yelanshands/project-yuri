extends RigidBody3D

var item_name: String = "Consumable"

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func use(interacter: Node) -> void:
	print("da doy")

func interact(interacter: Node) -> void:
	if interacter.has_method("update_inventory"):
		interacter.update_inventory(item_name, -1)
	else:
		use(interacter)
	queue_free()
