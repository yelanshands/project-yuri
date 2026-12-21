extends TextureProgressBar

var STAMINA_DECAY_SPEED: float = 8.0
var STAMINA_REGEN_SPEED: float
var STAMINA_REGEN_INTERVAL: float
var THRESHOLD: float = 0.1

var stamina_target: float = 100.0
var decaying: bool = false

var current_tween: Tween

func _ready() -> void:
	STAMINA_REGEN_SPEED = owner.STAMINA_REGEN
	STAMINA_REGEN_INTERVAL = owner.STAMINA_REGEN_INTERVAL
	max_value = owner.MAX_STAMINA
	stamina_target = owner.stamina

func update_stamina(stamina: float) -> void:
	if stamina_target == stamina:
		return
	
	if current_tween:
		current_tween.kill()
			
	if stamina > stamina_target:
		decaying = false
		stamina_target = stamina
		current_tween = create_tween()
		current_tween.tween_property(self, "value", stamina_target, STAMINA_REGEN_INTERVAL)
	else:
		stamina_target = stamina
		decaying = true

func invalidate() -> void:
	pass

func _process(delta: float) -> void:
	if decaying:
		value = globals.lerpcap(value, stamina_target, STAMINA_DECAY_SPEED * delta)
		if globals.is_equal_threshold(value, stamina_target, THRESHOLD):
			value = stamina_target
			decaying = false
