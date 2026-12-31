extends VBoxContainer

@onready var slime_check_box: CheckBox = $Slime
@export var radar_canvas: Control

func _ready() -> void: 
	var entries := get_node_or_null("/root/NotebookEntries")
	if entries == null:
		return
	
	for child in get_children():
		if child is CheckBox:
			child.queue_free()
	
	add_theme_constant_override("separation", 12)
	
	for enemy_type in entries.enemies.keys():
		var box := CheckBox.new()
		box.name = enemy_type
		box.text = enemy_type
		box.button_pressed = true
		box.custom_minimum_size = Vector2(0, 48)
		box.add_theme_font_size_override("font_size", 44)
		box.add_theme_constant_override("h_separation", 14)
		
		var entry: Dictionary = entries.enemies[enemy_type]
		if entry.has("Tracker Color"):
			box.add_theme_color_override("font_color", entry["Tracker Color"])
		
		box.toggled.connect(_on_enemy_toggled.bind(enemy_type))
		add_child(box)
	

func _on_enemy_toggled(pressed: bool, enemy_type: String) -> void:
	if radar_canvas != null:
		radar_canvas.set_enemy_type_enabled(enemy_type, pressed)



func _process(delta: float) -> void:
	pass
