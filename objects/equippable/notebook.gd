extends Pickuppable

@onready var pivot_paper: Node3D = $PivotPaper
@onready var pivot_cover: Node3D = $PivotCover

const COVER_OPENING_SPEED: float = 0.1
const PAPER_OPENING_SPEED: float = 0.05
const OPEN_ANGLE: float = deg_to_rad(179.9)
const CLOSE_ANGLE: float = deg_to_rad(0)



func _process(delta: float) -> void:
	pivot_paper.rotation.z = globals.lerpcap(pivot_paper.rotation.z, OPEN_ANGLE, PAPER_OPENING_SPEED, true)
	pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, OPEN_ANGLE, COVER_OPENING_SPEED, true)
