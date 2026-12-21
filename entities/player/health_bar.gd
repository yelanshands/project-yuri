extends TextureProgressBar

@onready var damage_bar: TextureProgressBar = $"../DamageBar"

var HEALTH_SPEED: float = 8.0
var DAMAGE_SPEED: float = 3.5
var THRESHOLD: float = 0.5

var health_target: float = 100.0
var healing: bool = false
var damaging: bool = false

func _ready() -> void:
	max_value = owner.MAX_HEALTH
	damage_bar.max_value = owner.MAX_HEALTH
	
	health_target = owner.health
	damage_bar.value = value

func update_health(health: int) -> void:
	if health_target != health:
		healing = true
		health_target = health

func _process(delta: float) -> void:
	if healing:
		value = globals.lerpcap(value, health_target, HEALTH_SPEED * delta)
		if globals.is_equal_threshold(value, health_target, THRESHOLD):
			value = health_target
			healing = false
			damaging = true
			
	if damaging:
		damage_bar.value = globals.lerpcap(damage_bar.value, health_target, DAMAGE_SPEED * delta)
		if globals.is_equal_threshold(damage_bar.value, health_target, THRESHOLD):
			damage_bar.value = health_target
			damaging = false
			if health_target <= 0.0:
				owner.die()
