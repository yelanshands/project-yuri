extends Node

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
	"Camera" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "Fujifilm Instax Mini 41.", 
		"flavor" : "Bwah", 
		"type" : "Other", 
		"scene" : preload("uid://bfkinsjut7tq0"), 
		"equip" : equip
	},
	"Notebook" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "This is a consumable.", 
		"flavor" : "\"Yada Yada...\"", 
		"type" : "Other", 
		"scene" : preload("uid://dqnhvafkjbb5p"), 
		"equip" : equip
	},
		"Tracker" : {
		"icon" : preload("res://icon.svg"), 
		"description" : "This is a consumable.", 
		"flavor" : "\"Yada Yada...\"", 
		"type" : "Other", 
		"scene" : preload("uid://csunrgpdwe07g"), 
		"equip" : equip
	}
}

func use_item(item: String, target: Node) -> bool:
	if "equip" in items[item]:
		var equipped = not target.inventory_dict[item][1]
		var type = items[item]["type"] if "type" in items[item] else null
		var current_equipment = target.equipped_weapon if type == "Weapon" else target.equipped_armor if type == "Armor" else target.equipped_other
		
		if equipped:
			if not current_equipment.is_empty():
				for itm in target.inventory_list.get_children():
					if itm.name == current_equipment:
						itm.update_equip_button(false)
						unequip(target, current_equipment)
						break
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
	var type = items[item]["type"] if "type" in items[item] else null
	var item_node = items[item]["scene"].instantiate()
	
	var attachment_node
	if type == "Weapon":
		attachment_node = target.get_node("Mesh/WeaponAttachment")
	elif type == "Armor":
		pass
	elif type == "Other":
		attachment_node = target.get_node("Mesh/OtherAttachment")
		
	#if attachment_node.get_child_count() > 0:
		#var prev_node = attachment_node.get_child(0)
		#if prev_node.camera_looping:
			#await prev_node.camera_loop_finished
		
	item_node.freeze = true
	item_node.get_node("Collision").disabled = true
	item_node.equipped = true
		
	attachment_node.add_child(item_node)
	
func unequip(target: Node, item: String) -> void:
	var type = items[item]["type"] if "type" in items[item] else null
	var item_node
	
	if type == "Weapon":
		item_node = target.get_node("Mesh/WeaponAttachment").get_child(0)
	elif type == "Armor":
		pass
	elif type == "Other":
		item_node = target.get_node("Mesh/OtherAttachment").get_child(0)
	
	item_node.visible = false
	item_node.equipped = false
	
	item_node.reparent(globals.player.mesh)
	
	if item_node.has_method("return_camera_loop") and not globals.camera.is_current():
		item_node.return_camera_loop()
		await item_node.camera_loop_finished
	
	item_node.queue_free()
	print(item_node.name)

# TO-DO: disable all equip buttons until camera_loop_finished
