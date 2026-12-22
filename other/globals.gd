extends Node

var player: CharacterBody3D = null

const MIN_LERP: float = 0.001
const MAX_LERP: float = 0.999

var items: Dictionary = {
	"Consumable" : [preload("res://icon.svg"), "This is a consumable.", "\"Yada Yada...\"", consume.bind(-50), null],
	"Weapon" : [preload("res://icon.svg"), "A very sharp sword. Handle with caution.", "Bwah", preload("uid://ner0urano6xx"), null, equip_weapon]
}

func use_item(item: String, target: Node) -> bool:
	if items[item][-1] is Callable:
		var equipped = not target.inventory_dict[item][1]
		target.inventory_dict[item][1] = equipped
		items[item][-1].call(target)
		return equipped
	else:
		items[item][-2].call(target)
		return false

func consume(target: Node, amount: int) -> void:
	if target.has_method("update_health"):
		target.update_health(amount)

func equip_weapon(target: Node) -> void:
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
