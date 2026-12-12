extends Node2D

class_name StoneImpact

# Small restrained dust puff when a stone fragment strikes the ground.
# No fire, magic, or glowing energy - pure pixel-style dust.

const LIFETIME := 0.22

@onready var _visual: Sprite2D = $Visual

var _timer := 0.0


func _ready() -> void:
	add_to_group("stone_impacts")
	_visual.texture = _make_dust_texture()
	_visual.texture_filter = CanvasItem.TextureFilter.TEXTURE_FILTER_LINEAR
	_visual.scale = Vector2(0.4, 0.4)
	_visual.position = Vector2(-4, -4)


func _make_dust_texture() -> ImageTexture:
	var size := 8
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := size / 2.0
	for y in range(size):
		for x in range(size):
			var d := Vector2(x, y).distance_to(Vector2(center, center))
			var alpha: float = clampf(1.0 - d / 3.0, 0.0, 1.0)
			var color := Color(0.72, 0.74, 0.70, alpha * 0.8)
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


func _process(delta: float) -> void:
	_timer += delta
	var t := _timer / LIFETIME
	if t >= 1.0:
		queue_free()
		return
	_visual.modulate.a = 1.0 - t
	_visual.scale = Vector2(0.4 + t * 1.6, 0.4 + t * 1.6)
