extends TextureProgressBar

var STAMINA_DECAY_SPEED: float = 8.0
var STAMINA_REGEN_SPEED: float = 0.5
var THRESHOLD: float = 0.5

var stamina_target: float = 100.0
var healing: bool = false

func _ready() -> void:
	max_value = owner.MAX_STAMINA
	stamina_target = owner.stamina

func update_stamina(stamina: int) -> void:
	if stamina_target != stamina:
		healing = true
		stamina_target = stamina

func invalidate() -> void:
	pass

func _process(delta: float) -> void:
	if healing:
		value = globals.lerpcap(value, stamina_target, 
			(STAMINA_DECAY_SPEED if value > stamina_target else STAMINA_REGEN_SPEED) * delta)
		if globals.is_equal_threshold(value, stamina_target, THRESHOLD):
			value = stamina_target
			healing = false
