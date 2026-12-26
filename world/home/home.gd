extends Node3D

var current_task = {
	"num" : 0,
	"task" : "",
	"description" : "",
	"rewards" : [],
	"distance" : 0.0
}

func _ready() -> void:
	#Dialogic.start("intro")
	#await Dialogic.timeline_ended
	
	Tasks.start_task(1, self)
	pass

func _process(_delta: float) -> void:
	pass
