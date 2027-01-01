extends VBoxContainer

@onready var slime_check_box: CheckBox = $Slime
@export var radar_canvas: Control

const NORMAL_TEXT := Color(0.92, 0.95, 0.93)
const HOVER_TEXT := Color(0.25, 1.0, 0.5)

var hovered_box: CheckBox = null

func _ready() -> void: 
	var entries := get_node_or_null("/root/NotebookEntries")
	if entries == null:
		return
	
	for child in get_children():
		if child is CheckBox:
			child.queue_free()
	
	add_theme_constant_override("separation", 12)
	
	var empty_style := StyleBoxEmpty.new()
	for enemy_type in entries.enemies.keys():
		var box := CheckBox.new()
		box.name = enemy_type
		box.text = enemy_type
		box.button_pressed = true
		box.custom_minimum_size = Vector2(0, 50)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.mouse_filter = Control.MOUSE_FILTER_STOP
		
		box.add_theme_font_size_override("font_size", 44)
		box.add_theme_constant_override("h_separation", 14)
		
		var entry = entries.enemies[enemy_type]
		var hover_color: Color = HOVER_TEXT
		if entry is Dictionary and entry.has("Tracker Color"):
			hover_color = entry["Tracker Color"]

		box.add_theme_color_override("font_color", NORMAL_TEXT)
		box.add_theme_color_override("font_pressed_color", NORMAL_TEXT)
		box.add_theme_color_override("font_hover_color", hover_color)
		box.add_theme_color_override("font_hover_pressed_color", hover_color)
		box.add_theme_color_override("font_focus_color", NORMAL_TEXT)
		
		for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			box.add_theme_stylebox_override(state, empty_style)
		
		box.toggled.connect(on_enemy_toggled.bind(enemy_type))
		add_child(box)

func on_enemy_toggled(pressed: bool, enemy_type: String) -> void:
	if radar_canvas != null:
		radar_canvas.set_enemy_type_enabled(enemy_type, pressed)

func clear_hover() -> void:
	if hovered_box != null:
		hovered_box.remove_theme_color_override("font_color")
		hovered_box.remove_theme_color_override("font_pressed_color")
		hovered_box = null
		
