extends Control

var _frames: int = 0

func _ready() -> void:
	print("RED_READY")

func _process(_delta: float) -> void:
	_frames += 1
	if _frames == 1:
		print("RED_PROCESS_START")
	if _frames == 100:
		print("RED_CAPTURING")
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png("user://red_cap.png")
		print("RED_SAVED")
		get_tree().quit()
