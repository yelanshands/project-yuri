extends Sprite3D

var camera: Camera3D

func _ready() -> void:
	camera = get_viewport().get_camera_3d()
	
func _process(_delta: float) -> void:
	if camera:
		var direction := camera.global_position - global_position
		global_rotation.y = atan2(-direction.x, -direction.z)
