extends HBoxContainer

@onready var icon_rect: TextureRect = $Icon
@onready var item_label: RichTextLabel = $Text/Name
@onready var desc_label: RichTextLabel = $Text/Description
@onready var flavor_label: RichTextLabel = $Text/FlavorText

var quantity: int = 0

func setup(item: String, info: Array, qty: int) -> bool:
	var icon: Texture2D = info[0]
	var desc: String = info[1]
	var flavor: String = info[2]
	
	if qty <= 0:
		queue_free()
		return false
		
	quantity = qty
	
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
