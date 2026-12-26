extends Node3D

const BOB_SPEED: float = 2.0
const BOB_STRENGTH: float = 0.5

var time: float = 0.0
var initial_pos: float

func _ready() -> void:
	initial_pos = position.y

func _process(delta: float) -> void:
	time += delta * BOB_SPEED
	
	position.y = initial_pos + sin(time) * BOB_STRENGTH
	rotation.y += delta * BOB_STRENGTH
