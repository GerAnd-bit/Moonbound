extends Area2D

const DEATH_EFFECT := preload("res://scenes/effects/enemy_death_effect.tscn")

@export var patrol_min := 1150.0
@export var patrol_max := 1330.0
@export var speed := 26.0
@export var bob_amplitude := 4.0
@export var bob_frequency := 1.6

var _dir := 1.0
var _base_y := 0.0
var _bob_time := 0.0
var defeated := false

@onready var _visual: AnimatedSprite2D = $Visual


func _ready() -> void:
	_base_y = position.y
	_visual.play("Flap")


func _process(delta: float) -> void:
	if defeated:
		return
	_bob_time += delta
	position.x += _dir * speed * delta
	if position.x >= patrol_max:
		position.x = patrol_max
		_dir = -1.0
	elif position.x <= patrol_min:
		position.x = patrol_min
		_dir = 1.0
	position.y = _base_y + sin(_bob_time * bob_frequency * TAU) * bob_amplitude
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