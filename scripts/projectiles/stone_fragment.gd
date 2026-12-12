extends Area2D

class_name StoneFragment

# Ballistic stone projectile. Fires in an arc under gravity, damages the player
# on contact, and cleans itself up on ground hit / arena exit / lifetime expiry.
# Reuses the existing player respawn mechanism (no new health system).

const PROJECTILE_GROUP := "stone_projectiles"

@export var speed := 350.0
@export var projectile_gravity := 200.0
@export var life_time := 4.0
@export var impact_effect: PackedScene = preload("res://scenes/effects/stone_impact.tscn")

var velocity: Vector2 = Vector2.ZERO
var _spent := false
var _life_timer := 0.0

@onready var _visual: Sprite2D = $Visual


func _ready() -> void:
	add_to_group("stone_projectiles")
	monitoring = true
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	_life_timer = life_time
	_visual.texture = _make_stone_texture()
	_visual.texture_filter = CanvasItem.TextureFilter.TEXTURE_FILTER_LINEAR
	_visual.scale = Vector2(1.5, 1.5)


func _make_stone_texture() -> ImageTexture:
	var size := 8
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := size / 2.0
	var radius := 3.2
	for y in range(size):
		for x in range(size):
			var d := Vector2(x, y).distance_to(Vector2(center, center))
			var color := Color(0, 0, 0, 0)
			if d < radius:
				var shade: float = clampf(0.55 - (y - center) * 0.06, 0.35, 1.0)
				color = Color(0.52 * shade, 0.56 * shade, 0.50 * shade, 1.0)
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


func _physics_process(delta: float) -> void:
	if _spent:
		return
	velocity.y += projectile_gravity * delta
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
	if body is MoonboundPlayer or body.has_method("take_damage"):
		_apply_player_damage(body)
		_spend()
		return
	if body.get_class() == "CaveGuardian":
		# Projectiles must not damage Cave Guardian.
		_spend()
		return
	_spawn_impact(global_position)
	_spend()


func _apply_player_damage(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage()


func _spawn_impact(pos: Vector2) -> void:
	if impact_effect == null:
		return
	var parent := get_parent()
	if parent == null:
		return
	var effect := impact_effect.instantiate()
	parent.add_child(effect)
	effect.global_position = pos
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_sfx", "impact")
		am.call("play_sfx", "guardian_stone")


func _spend() -> void:
	if _spent:
		return
	_spent = true
	queue_free()
