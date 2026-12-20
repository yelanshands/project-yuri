extends RigidBody3D

var item_name: String = "Consumable"
var icon: Texture2D = preload("res://icon.svg")
var desc: String = "This is a consumable."
var flavor: String = "\"Yada Yada...\""

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func use(interacter: Node) -> void:
	print("da doy")

func interact(interacter: Node) -> void:
	if interacter.has_method("update_inventory"):
		interacter.update_inventory(self, item_name, 1)
	else:
		use(interacter)
	self.queue_free()
