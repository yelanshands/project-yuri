extends Node

const task_marker: PackedScene = preload("uid://2bmcispewdwv")

var player: CharacterBody3D = null

var placeholder_task: Dictionary = {
	"task" : "Go find a job",
	"description" : "Chop chop",
	"locations" : [Vector3(0, 0, 0)]
}

var main_tasks: Dictionary = {
	1 : {
		"task" : "Kill an enemy",
		"description" : "Da doy",
		"rewards" : {
			"Consumable" : 1,
			"Weapon" : 1
			},
		"locations" : ["Enemy"],
		"check" : task1_condition
	}
}

func start_task(task_num: int, scene: Node) -> void:
	var task
	if task_num <= 0:
		if task_num == 0:
			task = placeholder_task
		else:
			pass
	else:
		task = main_tasks[task_num]
		
	if "locations" in task:
		for location in task["locations"]:
			var marker = task_marker.instantiate()
			marker.position = location if location is Vector3 else Vector3.ZERO
			marker.following_node = scene.get_node(location) if location is not Vector3 else null
			scene.get_node("TaskMarkers").add_child(marker)
			
	scene.current_task["num"] = task_num
	scene.current_task["task"] = task["task"]
	scene.current_task["description"] = task["description"]
	scene.current_task["rewards"] = task["rewards"] if "rewards" in task else null
	scene.current_task["distance"] = update_distance(task_num, scene) if "locations" in task else null
	scene.update_task_ui()
	
func update_distance(task_num: int, scene: Node) -> int:
	return roundi(player.global_position.distance_squared_to(get_nearest_task_location(task_num, scene)) / 20.0)

func get_nearest_task_location(task_num: int, scene: Node) -> Vector3:
	var locations
	if task_num <= 0:
		if task_num == 0:
			locations = placeholder_task["locations"]
		else:
			pass
	else:
		locations = main_tasks[task_num]["locations"]
		
	var nearest_location: Vector3
	var min_distance = INF
	
	for location in locations:
		var pos
		if location is Vector3:
			pos = location
		elif scene.get_node(location).is_node_ready():
			var node = scene.get_node_or_null(location)
			if node and node.is_node_ready():
				pos = node.global_position
		else:
			pos = Vector3.ZERO
			
		var distance = player.global_position.distance_to(pos)
		if distance < min_distance:
			min_distance = distance
			nearest_location = pos
	
	return nearest_location
	

func check_completion(task_num: int, scene: Node) -> bool:
	var task
	if task_num <= 0:
		if task_num == 0:
			task = placeholder_task
		else:
			pass
	else:
		task = main_tasks[task_num]
	
	var completed
	if "check" in task:
		completed = main_tasks[task_num]["check"].call(scene)
	else:
		completed = false
	
	if completed:
		if "rewards" in task:
			for reward in task["rewards"]:
				player.update_inventory(reward, task["rewards"][reward])
			
		for task_marker in scene.get_node("TaskMarkers").get_children():
			task_marker.queue_free()
			
		if task_num > 0:
			if task_num < main_tasks.size():
				start_task(task_num + 1, scene)
			else:
				start_task(0, scene)
		elif task_num == 0:
			start_task(0, scene)
		else:
			pass
				
		
	return completed

func task1_condition(scene: Node) -> bool:
	if player.enemies_killed >= 1:
		return true
	
	return false
