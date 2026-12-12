extends Area2D

class_name BlueFireball

# Blue fireball projectile fired by the Cave Guardian. Travels in a straight
# line toward the player's position at launch (no homing). Reuses the existing
# level hazard/respawn mechanism when it hits the player.

const PROJECTILE_GROUP := "blue_fireball_projectiles"

@export var speed := 300.0
@export var life_time := 3.0

var velocity: Vector2 = Vector2.ZERO
var _spent := false
var _life_timer := 0.0

@onready var _visual: Sprite2D = $Visual


func _ready() -> void:
	add_to_group(PROJECTILE_GROUP)
	monitoring = true
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	_life_timer = life_time
	_visual.texture = _make_fireball_texture()
	_visual.texture_filter = CanvasItem.TextureFilter.TEXTURE_FILTER_LINEAR
	_visual.scale = Vector2(1.5, 1.5)
	# Trail is drawn to the left in the texture; flip so it trails behind.
	if velocity.x < 0:
		_visual.flip_h = true


func _make_fireball_texture() -> ImageTexture:
	var size := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(8.0, 8.0)
	for y in range(size):
		for x in range(size):
			var p := Vector2(x, y)
			var d := p.distance_to(center)
			var color := Color(0, 0, 0, 0)
			# Outer cyan glow.
			if d < 7.0:
				var glow := 1.0 - d / 7.0
				color = Color(0.2, 0.7, 1.0, 0.45 * glow)
			# Inner luminous cyan core.
			if d < 4.0:
				var core := 1.0 - d / 4.0
				color = Color(0.4, 0.9, 1.0, 0.9 * core)
			# Short horizontal trail behind the fireball (extends left).
			if x < 8.0 and abs(y - 8.0) < 2.5 and (8.0 - x) < 6.0:
				color = Color(0.6, 0.9, 1.0, 0.7)
			# Vivid electric blue center.
			if d < 1.8:
				color = Color(0.2, 0.6, 1.0, 1.0)
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	position += velocity * delta
	_life_timer -= delta
	if _life_timer <= 0.0:
		_spend()
		return
	if position.x < -60.0 or position.x > 1020.0 or position.y > 840.0:
		_spend()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if body is MoonboundPlayer:
		var level := get_parent()
		if level != null and level.has_method("_on_hazard_body_entered"):
			level.call("_on_hazard_body_entered", body)
		_spend()
		return
	# Remove on contact with terrain, the Guardian, or other enemies without
	# damaging them.
	_spend()


func _spend() -> void:
	if _spent:
		return
	_spent = true
	queue_free()
