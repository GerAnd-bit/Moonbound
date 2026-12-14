extends Area2D

const SPEED := 300.0
const MAX_DISTANCE := 500.0

var _dir := 1.0
var _travelled := 0.0
var _spent := false

@onready var _visual: Sprite2D = $Visual


func setup(direction: int) -> void:
	_dir = float(direction)


func _ready() -> void:
	add_to_group("lantern_fire_projectiles")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_visual.flip_h = _dir < 0.0


func _physics_process(delta: float) -> void:
	if _spent:
		return
	var step := SPEED * delta
	position.x += _dir * step
	_travelled += step
	if _travelled >= MAX_DISTANCE:
		_spend()


func _spend() -> void:
	if _spent:
		return
	_spent = true
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _spent:
		return
	if area.has_method("take_projectile_hit"):
		area.take_projectile_hit()
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_sfx", "lantern_impact")
	_spend()


func _on_body_entered(body: Node2D) -> void:
	if _spent:
		return
	if body is MoonboundPlayer:
		return
	if body.has_method("take_projectile_hit"):
		body.take_projectile_hit()
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_sfx", "lantern_impact")
	_spend()