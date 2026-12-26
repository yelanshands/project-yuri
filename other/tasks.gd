extends Node

const task_marker: PackedScene = preload("uid://2bmcispewdwv")

var player: CharacterBody3D = null

var main_tasks: Dictionary = {
	1 : {
		"task" : "Da doy",
		"description" : "sdsdlasjkd",
		"rewards" : [],
		"locations" : [Vector3(0, 1, 0)],
		"check" : task1
	}
}

func start_task(task_num: int, scene: Node, special_task: int = 0) -> void:
	var task
	if special_task:
		return
	else:
		task = main_tasks[task_num]
		
	if "locations" in task:
		for location in task["locations"]:
			var marker = task_marker.instantiate()
			marker.position = location
			scene.get_node("TaskMarkers").add_child(marker)
			
	scene.current_task["num"] = task_num
	scene.current_task["task"] = task["task"]
	scene.current_task["description"] = task["description"]
	scene.current_task["rewards"] = task["rewards"]
	update_distance(task_num, scene, special_task)
	
func update_distance(task_num: int, scene: Node, special_task: int = 0) -> void:
	var locations
	if special_task:
		return
	else:
		locations = main_tasks[task_num]["locations"]
		
	scene.current_task["distance"] = roundi(locations.map(func(location): 
		return location.distance_to(player.global_position)).min())

func check_completion(task_num: int, scene: Node, special_task: int = 0) -> bool:
	var completed: bool = main_tasks[task_num]["check"].call(scene)
	# TO-DO: give rewards
	return completed

func task1(scene: Node) -> bool:
	if 1 + 1 == 2:
		return true
	
	return false
