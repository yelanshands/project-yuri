extends Node3D

@onready var mesh: MeshInstance3D = $Mesh

const BOB_SPEED: float = 2.0
const BOB_STRENGTH: float = 0.1

var time: float = 0.0
var initial_pos: float

func _ready() -> void:
	initial_pos = mesh.position.z

func _process(delta: float) -> void:
	time += delta * BOB_SPEED
	
	mesh.position.z = initial_pos + sin(time) * BOB_STRENGTH
	
