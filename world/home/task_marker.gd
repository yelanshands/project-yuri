extends Node3D

@onready var bottom_mesh: MeshInstance3D = $Bottom
@onready var top_mesh: MeshInstance3D = $Top

const BOB_SPEED: float = 2.0
const BOB_STRENGTH: float = 0.15

var time: float = 0.0
var initial_y_pos: float
var following_node: Node = null
var offset_y_pos: float = 1.0

func _ready() -> void:
	initial_y_pos = position.y + offset_y_pos

func _process(delta: float) -> void:
	time += delta * BOB_SPEED
	
	if following_node != null:
		global_position = following_node.global_position
		
	position.y = initial_y_pos + sin(time) * BOB_STRENGTH
	bottom_mesh.rotation.y += delta * BOB_SPEED * BOB_STRENGTH
	top_mesh.rotation.y -= delta * BOB_SPEED * BOB_STRENGTH
