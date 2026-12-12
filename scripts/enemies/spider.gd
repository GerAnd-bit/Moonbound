extends Area2D

const DEATH_EFFECT := preload("res://scenes/effects/enemy_death_effect.tscn")
const BODY_HALF := 6.0

@export var upper_limit := 10.0
@export var lower_limit := 78.0
@export var speed := 20.0
@export var lower_pause := 0.5
@export var upper_pause := 0.4
@export var timing_variation := 0.15

var _state := 0
var _timer := 0.0
var _web: Line2D
var _visual: AnimatedSprite2D
var defeated := false


func _ready() -> void:
	_web = get_node("../Web")
	_visual = $Visual
	_visual.play("Idle")
	position.y = upper_limit
	_update_web()
	_ensure_contact_connected()


func _ensure_contact_connected() -> void:
	var level := get_parent().get_parent()
	if level == null or not level.has_method("_on_hazard_body_entered"):
		return
	var handler := Callable(level, "_on_hazard_body_entered")
	if not body_entered.is_connected(handler):
		body_entered.connect(handler)


func _process(delta: float) -> void:
	if defeated:
		return
	match _state:
		0:
			position.y += speed * delta
			if position.y >= lower_limit:
				position.y = lower_limit
				_state = 1
				_timer = lower_pause + randf_range(-timing_variation, timing_variation)
		1:
			_timer -= delta
			if _timer <= 0.0:
				_state = 2
		2:
			position.y -= speed * delta
			if position.y <= upper_limit:
				position.y = upper_limit
				_state = 3
				_timer = upper_pause + randf_range(-timing_variation, timing_variation)
		3:
			_timer -= delta
			if _timer <= 0.0:
				_state = 0
	_update_web()


func _update_web() -> void:
	_web.points = PackedVector2Array([Vector2(0, 0), Vector2(0, position.y - BODY_HALF)])


func take_projectile_hit() -> void:
	if defeated:
		return
	defeated = true
	set_process(false)
	monitoring = false
	collision_layer = 0
	collision_mask = 0
	_visual.visible = false
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_sfx", "defeat")
	_spawn_death_effect()
	get_parent().queue_free()


func _spawn_death_effect() -> void:
	var effect := DEATH_EFFECT.instantiate()
	get_parent().get_parent().add_child(effect)
	effect.global_position = global_position