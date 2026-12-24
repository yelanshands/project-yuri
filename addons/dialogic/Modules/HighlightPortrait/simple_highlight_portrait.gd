@tool
extends DialogicPortrait

@export_group('Main')
@export_file var image := ""

var emotion: TextureRect
var current_tween: Tween
var unhighlighted_color := Color.DARK_GRAY
var emotion_active := false
var emotion_offsets := {
	"finn": Vector2(2100, 650),
	"jett": Vector2(1850, 650),
	"saebyeok": Vector2(1650, 650),
	"raine": Vector2(1800, 650),
	"toddynho": Vector2(200, 300),
	"koki": Vector2(350, 500)
}

## Variables prefixed with `state_` will get copied to the next portrait if it uses the same scene.
var state_highlighted := false
var state_prev_z_index := 0



## Load anything related to the given character and portrait
func _update_portrait(passed_character:DialogicCharacter, passed_portrait:String) -> void:
	apply_character_and_portrait(passed_character, image)

	apply_texture($Portrait, image)

func _set_extra_data(data: String) -> void:
	emotion = get_node("Portrait/emotion")
	
	if current_tween and current_tween.is_valid():
		current_tween.kill()
	current_tween = create_tween()
	
	if data.to_lower() == "none" or data == "":
		clear_emotion()
	else:
		var emotion_data = data.split(":")
		emotion.set_position(emotion_offsets[emotion_data[0]])
		emotion.texture = load("res://assets/emotions/" + emotion_data[1] + ".png")
		emotion.show()
		emotion.modulate.a = 0.0
		current_tween.tween_property(emotion, "modulate:a", 1.0, 0.3)
		emotion_active = true

func _ready() -> void:
	if Engine.is_editor_hint():
		return
		
	Dialogic.Text.about_to_show_text.connect(_on_about_to_show_text)
	
	if Dialogic.Text.get_current_speaker() == character or state_highlighted:
		self.modulate = Color.WHITE
		state_highlighted = true
	else:
		self.modulate = unhighlighted_color
		state_highlighted = false


func _should_do_portrait_update(_character: DialogicCharacter, _portrait: String) -> bool:
	return false

func _on_about_to_show_text(_text_info: Dictionary) -> void:
	if emotion_active:
		clear_emotion()

func clear_emotion() -> void:
	if current_tween and current_tween.is_valid():
		current_tween.kill()
	
	current_tween = create_tween()
	current_tween.tween_property(emotion, "modulate:a", 0.0, 0.2)
	await current_tween.finished
	if not emotion_active: 
		emotion.hide()

func _highlight() -> void:
	create_tween().tween_property(self, 'modulate', Color.WHITE, 0.0)
	state_prev_z_index = DialogicUtil.autoload().Portraits.get_character_info(character).get('z_index', 0)
	DialogicUtil.autoload().Portraits.change_character_z_index(character, 99)
	state_highlighted = true


func _unhighlight() -> void:
	create_tween().tween_property(self, 'modulate', unhighlighted_color, 0.15)
	DialogicUtil.autoload().Portraits.change_character_z_index(character, state_prev_z_index)
	state_highlighted = false
