extends Node

var player: CharacterBody3D = null

const MIN_LERP: float = 0.001
const MAX_LERP: float = 0.999

var items: Dictionary = {
	"Consumable" : [preload("res://icon.svg"), "This is a consumable.", "\"Yada Yada...\"", "", preload("uid://cva6dgoy85uuf"), consume.bind(-50), null],
	"Weapon" : [preload("res://icon.svg"), "A very sharp sword. Handle with caution.", "Bwah", "Weapon", preload("uid://ner0urano6xx"), null, equip],
	"MiscWeapon" : [preload("res://icon.svg"), "A very sharp sword. Handle with caution.", "Bwah", "Weapon", preload("uid://ner0urano6xx"), null, equip]
}

func use_item(item: String, target: Node, inventory_item: Node = null) -> bool:
	if items[item][-1] is Callable:
		var equipped = not target.inventory_dict[item][1]
		var type = items[item][-4]
		var current_equipment = target.equipped_weapon if type == "Weapon" else target.equipped_armor if type == "Armor" else target.equipped_other
		
		if equipped:
			if not current_equipment.is_empty():
				for itm in target.inventory_list.get_children():
					if itm.name == current_equipment:
						itm.update_equip_button(false)
						unequip(target, item)
				target.inventory_dict[current_equipment][1] = false
		else:
			unequip(target, item)
			
		target.inventory_dict[item][1] = equipped
		if type == "Weapon":
			target.equipped_weapon = item if equipped else ""
		elif type == "Armor":
			target.equipped_armor = item if equipped else ""
		elif type == "Other":
			target.equipped_other = item if equipped else ""
		
		if equipped:
			items[item][-1].call(target, item)
			
		return equipped
	else:
		items[item][-2].call(target)
		return false

func consume(target: Node, amount: int) -> void:
	if target.has_method("update_health"):
		target.update_health(amount)

func equip(target: Node, item: String) -> void:
	var type = items[item][-4]
	var item_node = items[item][-3].instantiate()
	if type == "Weapon":
		item_node.freeze = true
		item_node.get_node("Collision").disabled = true
		target.get_node("Mesh/WeaponAttachment").add_child(item_node)
	elif type == "Armor":
		pass
	elif type == "Other":
		pass
	
func unequip(target: Node, item: String) -> void:
	var type = items[item][-4]
	if type == "Weapon":
		print(target.get_node("Mesh/WeaponAttachment").get_children())
		target.get_node("Mesh/WeaponAttachment").get_child(0).queue_free()
		print(target.get_node("Mesh/WeaponAttachment").get_children())
	elif type == "Armor":
		pass
	elif type == "Other":
		pass

func lerpcap(from, to, weight, angle: bool = false):
	if from is float and to is float:
		if is_equal_approx(from, to):
			return to
	else:
		if from.is_equal_approx(to):
			return to
	if angle:
		return lerp_angle(from, to, clamp(weight, MIN_LERP, MAX_LERP))
	return lerp(from, to, clamp(weight, MIN_LERP, MAX_LERP))

func is_equal_threshold(a: float, b: float, threshold: float) -> bool:
	return abs(a - b) <= threshold
