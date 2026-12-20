extends HBoxContainer

@onready var icon_rect: TextureRect = $Icon
@onready var item_label: RichTextLabel = $Text/Name
@onready var desc_label: RichTextLabel = $Text/Description
@onready var flavor_label: RichTextLabel = $Text/FlavorText

func setup(item: String, icon: Texture2D, desc: String, flavor: String, quantity: int) -> void:
	name = item
	icon_rect.texture = icon
	item_label.text = item + ((" x" + str(quantity)) if quantity > 1 else "")
	desc_label.text = desc
	flavor_label.text = flavor
