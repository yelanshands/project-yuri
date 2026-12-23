extends HBoxContainer

@onready var icon_rect: TextureRect = $Icon
@onready var item_label: RichTextLabel = $Text/Additional/Name
@onready var desc_label: RichTextLabel = $Text/Description
@onready var flavor_label: RichTextLabel = $Text/FlavorText
@onready var use_button: Button = $Text/Additional/Button

var quantity: int = 0
var equippable: bool

func setup(item: String, info: Dictionary, qty: int) -> bool:
	var icon: Texture2D = info["icon"]
	var desc: String = info["description"]
	var flavor: String = info["flavor"]
	var usable: bool = "use" in info
	equippable = "equip" in info
	
	if qty <= 0:
		queue_free()
		return false
		
	quantity = qty
	
	use_button.text = "Equip" if equippable else "Use"
	use_button.visible = usable or equippable
	name = item
	icon_rect.texture = icon
	item_label.text = item + ((" x" + str(qty)) if qty > 1 else "")
	desc_label.text = desc
	flavor_label.text = flavor
	return true

func update_quantity(qty: int) -> bool:
	if qty <= 0:
		queue_free()
		return false
	
	quantity = qty
	
	item_label.text = name + ((" x" + str(qty)) if qty > 1 else "")
	return true

func _on_item_used() -> void:
	if equippable:
		update_equip_button(globals.use_item(name, globals.player))
	else:
		globals.use_item(name, globals.player)
		globals.player.update_inventory(name, -1)

func update_equip_button(equipped: bool) -> void:
	use_button.text = "Unequip" if equipped else "Equip"
	
