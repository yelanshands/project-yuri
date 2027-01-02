extends Node

var player: CharacterBody3D = null
var camera: Camera3D = null
var day: int = 1

const MIN_LERP: float = 0.001
const MAX_LERP: float = 0.999

func _ready() -> void:
	if not Dialogic.is_node_ready():
		await Dialogic.ready

	Dialogic.Text.speaker_updated.connect(update_speaker)

func update_speaker(character: DialogicCharacter) -> void:
	for chara in Dialogic.Portraits.get_joined_characters():
		Dialogic.Portraits.change_character_z_index(chara, 0)
		
	if character != null and Dialogic.Portraits.is_character_joined(character):
		Dialogic.Portraits.change_character_z_index(character, 1)

func lerpcap(from, to, weight, angle: bool = false):
	if angle:
		return lerp_angle(from, to, clamp(weight, MIN_LERP, MAX_LERP))
	elif from is float and to is float:
		if is_equal_approx(from, to):
			return to
	else:
		if from.is_equal_approx(to):
			return to
	
	return lerp(from, to, clamp(weight, MIN_LERP, MAX_LERP))

func is_equal_threshold(a: float, b: float, threshold: float) -> bool:
	return abs(a - b) <= threshold
	
func is_equal_threshold_vector(a: Vector3, b: Vector3, threshold: float) -> bool:
	return a.distance_to(b) <= threshold
