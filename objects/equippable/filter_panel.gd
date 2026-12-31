extends VBoxContainer

@onready var slime_check_box: CheckBox = $Slime
@export var radar_canvas: Control

var _hovered_box: CheckBox = null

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
		box.custom_minimum_size = Vector2(0, 50)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.mouse_filter = Control.MOUSE_FILTER_STOP
		
		box.add_theme_font_size_override("font_size", 44)
		box.add_theme_constant_override("h_separation", 14)
		
		var normal_text := Color(0.92, 0.95, 0.93)
		var hover_text := Color(0.25, 1.0, 0.5)
		box.add_theme_color_override("font_color", normal_text)
		box.add_theme_color_override("font_pressed_color", normal_text)
		box.add_theme_color_override("font_hover_color", hover_text)
		box.add_theme_color_override("font_hover_pressed_color", hover_text)
		box.add_theme_color_override("font_focus_color", normal_text)
		
		var empty_style := StyleBoxEmpty.new()
		box.add_theme_stylebox_override("normal", empty_style)
		box.add_theme_stylebox_override("hover", empty_style)
		box.add_theme_stylebox_override("pressed", empty_style)
		box.add_theme_stylebox_override("hover_pressed", empty_style)
		box.add_theme_stylebox_override("focus", empty_style)
		
		
		box.toggled.connect(_on_enemy_toggled.bind(enemy_type))
		add_child(box)
		
		box.mouse_entered.connect(_on_box_mouse_entered.bind(box))
		#box.mouse_exited.connect(_on_box_mouse_exited.bind(box))
	

func _on_enemy_toggled(pressed: bool, enemy_type: String) -> void:
	if radar_canvas != null:
		radar_canvas.set_enemy_type_enabled(enemy_type, pressed)
	print("toggled:", enemy_type, " -> ", pressed)

func _on_box_mouse_entered(box: CheckBox) -> void:
	if _hovered_box != null and _hovered_box != box:
		_hovered_box.remove_theme_color_override("font_color")
		


func _process(delta: float) -> void:
	pass
