extends Node3D

@onready var task_ui: VBoxContainer = $CanvasLayer/Margin/TaskUI
@onready var title_label: Label = task_ui.get_node("Title")
@onready var description_label: Label = task_ui.get_node("Description")
@onready var rewards_label: Label = task_ui.get_node("Rewards")
@onready var distance_label: Label = task_ui.get_node("Distance")

var current_task = {
	"num" : 0,
	"task" : "",
	"description" : "",
	"rewards" : null,
	"distance" : null
}

func _ready() -> void:
	update_task_ui()
	
	#Dialogic.start("private_jet")
	#await Dialogic.timeline_ended
	#
	#Dialogic.start("intro")
	#await Dialogic.timeline_ended
	
	Tasks.start_task(1, self)

func _process(_delta: float) -> void:
	if current_task["distance"] != null:
		task_ui.get_node("Distance").text = ("Distance: " + str(Tasks.update_distance(current_task["num"], self)) + "m")
		globals.player.task_pointer.look_at(Tasks.get_nearest_task_location(current_task["num"], self))
	Tasks.check_completion(current_task["num"], self)
	
func update_task_ui() -> void:
	title_label.text = ("Task: " + current_task["task"]) if not current_task["task"].is_empty() else ""
	description_label.text = current_task["description"]
	
	if current_task["distance"] != null:
		distance_label.text = ("Distance: " + str(Tasks.update_distance(current_task["num"], self)) + "m")
	else:
		distance_label.text = ""
	distance_label.visible = current_task["distance"] != null
	
	if current_task["rewards"] != null:
		var rewards_msg: String = "Rewards:"
		for reward in current_task["rewards"]:
			rewards_msg += "\n > " + reward + " x" + str(current_task["rewards"][reward])
		rewards_label.text = rewards_msg
	else:
		rewards_label.text = ""
	rewards_label.visible = current_task["rewards"] != null
