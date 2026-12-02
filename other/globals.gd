extends Node

var player: CharacterBody3D = null

const MIN_LERP: float = 0.01
const MAX_LERP: float = 0.99

func lerpcap(from, to, weight):
	if is_equal_approx(from, to):
		return to
		
	return lerp(from, to, clamp(weight, MIN_LERP, MAX_LERP))
