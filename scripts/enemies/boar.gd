extends Area2D

const DEATH_EFFECT := preload("res://scenes/effects/enemy_death_effect.tscn")

@export var patrol_min := 1050.0
@export var patrol_max := 1190.0
@export var speed := 37.0

var _dir := 1.0
var _start_x := 0.0
var defeated := false

@onready var _visual: AnimatedSprite2D = $Visual


func _ready() -> void:
	_start_x = position.x
	_visual.play("Walk")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if defeated:
		return
	if body is MoonboundPlayer:
		if body.is_invulnerable:
			return
		var level := get_parent()
		if level != null and level.has_method("_on_hazard_body_entered"):
			level.call("_on_hazard_body_entered", body)


func _process(delta: float) -> void:
	if defeated:
		return
	position.x += _dir * speed * delta
	if position.x >= patrol_max:
		position.x = patrol_max
		_dir = -1.0
	elif position.x <= patrol_min:
		position.x = patrol_min
		_dir = 1.0
	_visual.flip_h = _dir < 0.0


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
	queue_free()


func _spawn_death_effect() -> void:
	var effect := DEATH_EFFECT.instantiate()
	get_parent().add_child(effect)
	effect.global_position = global_position


func reset_patrol() -> void:
	if defeated:
		return
	position.x = _start_x
	_dir = 1.0
	_visual.flip_h = false
