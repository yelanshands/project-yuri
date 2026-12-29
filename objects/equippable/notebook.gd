extends Pickuppable

@onready var pivot_paper_1: Node3D = $PivotPaper1
@onready var pivot_paper_2: Node3D = $PivotPaper2
@onready var pivot_paper_3: Node3D = $PivotPaper3
@onready var pivot_cover: Node3D = $PivotCover
@onready var pivot_cover_text: Node3D = $PivotCoverText

const COVER_OPENING_SPEED: float = 0.1
const PAPER_1_OPENING_SPEED: float = 0.05
const PAPER_2_OPENING_SPEED: float = 0.035
#const PAPER_OPENING_SPEED: float = 0.3
const OPEN_ANGLE: float = deg_to_rad(179.9)
const CLOSE_ANGLE: float = deg_to_rad(0)



func _process(delta: float) -> void:
	pivot_paper_1.rotation.z = globals.lerpcap(pivot_paper_1.rotation.z, OPEN_ANGLE, PAPER_1_OPENING_SPEED, true)
	pivot_paper_2.rotation.z = globals.lerpcap(pivot_paper_2.rotation.z, OPEN_ANGLE, PAPER_2_OPENING_SPEED, true)
	#pivot_paper_3.rotation.z = globals.lerpcap(pivot_paper_3.rotation.z, OPEN_ANGLE, PAPER_3_OPENING_SPEED, true)
	pivot_cover.rotation.z = globals.lerpcap(pivot_cover.rotation.z, OPEN_ANGLE, COVER_OPENING_SPEED, true)
	pivot_cover_text.rotation.z = globals.lerpcap(pivot_cover.rotation.z, OPEN_ANGLE, COVER_OPENING_SPEED, true)
