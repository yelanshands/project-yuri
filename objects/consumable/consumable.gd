extends RigidBody3D

var consumable_name: String = "Consumable"

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func use(interacter: Node) -> void:
	print("da doy")

func interact(interacter: Node) -> void:
	if "inventory" in interacter:
		interacter.inventory[consumable_name] = interacter.inventory.get(consumable_name, 0) + 1
		print(interacter.inventory)
	else:
		use(interacter)
	self.queue_free()
