extends Node

var player: CharacterBody3D = null

const MIN_LERP: float = 0.001
const MAX_LERP: float = 0.999

var items: Dictionary = {
	"Consumable" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "This is a consumable.", 
		"flavor" : "\"Yada Yada...\"", 
		"type" : "", 
		"scene" : preload("uid://cva6dgoy85uuf"), 
		"use" : consume.bind(-50)
	},
	"Weapon" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "A very sharp sword. Handle with caution.", 
		"flavor" : "Bwah", 
		"atk" : 20.0,
		"crit" : 100.0,
		"type" : "Weapon", 
		"scene" : preload("uid://ner0urano6xx"), 
		"equip" : equip
	},
	"MiscWeapon" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "A very sharp sword. Handle with caution.", 
		"flavor" : "Bwah", 
		"type" : "Weapon", 
		"scene" : preload("uid://ner0urano6xx"), 
		"equip" : equip
	}
}

func _ready() -> void:
	if not Dialogic.is_node_ready():
		await Dialogic.ready

	Dialogic.Text.speaker_updated.connect(update_speaker)

func update_speaker(character: DialogicCharacter) -> void:
	for char in Dialogic.Portraits.get_joined_characters():
		Dialogic.Portraits.change_character_z_index(char, 0)
		
	if character != null and Dialogic.Portraits.is_character_joined(character):
		Dialogic.Portraits.change_character_z_index(character, 1)

func use_item(item: String, target: Node) -> bool:
	if "equip" in items[item]:
		var equipped = not target.inventory_dict[item][1]
		var type = items[item]["type"]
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
			items[item]["equip"].call(target, item)
			
		return equipped
	else:
		items[item]["use"].call(target)
		return false

func consume(target: Node, amount: int) -> void:
	if target.has_method("update_health"):
		target.update_health(amount, null)

func equip(target: Node, item: String) -> void:
	var type = items[item]["type"]
	var item_node = items[item]["scene"].instantiate()
	if type == "Weapon":
		item_node.freeze = true
		item_node.get_node("Collision").disabled = true
		item_node.equipped = true
		target.get_node("Mesh/WeaponAttachment").add_child(item_node)
	elif type == "Armor":
		pass
	elif type == "Other":
		pass
	
func unequip(target: Node, item: String) -> void:
	var type = items[item]["type"]
	if type == "Weapon":
		var item_node = target.get_node("Mesh/WeaponAttachment").get_child(0)
		item_node.equipped = true
		item_node.queue_free()
		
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
