extends Control

var _frames: int = 0

func _process(_delta: float) -> void:
	_frames += 1
	if _frames == 100:
		var vp: Viewport = $Viewport
		var img: Image = vp.get_texture().get_image()
		img.save_png("user://vp_cap.png")
		get_tree().quit()
