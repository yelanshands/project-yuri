extends Node3D

func _ready() -> void:
	Dialogic.start("intro")
	await Dialogic.timeline_ended

func _process(_delta: float) -> void:
	pass
