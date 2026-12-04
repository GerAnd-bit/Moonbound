class_name MoonboundPlayer
extends CharacterBody2D

const MAX_SPEED := 110.0
const ACCELERATION := 900.0
const DECELERATION := 1100.0
const JUMP_VELOCITY := -250.0
const GRAVITY := 780.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER_TIME := 0.12
const SHOOT_COOLDOWN := 0.45
const LANTERN_OFFSET := Vector2(5.0, 0.0)
const PROJECTILE_SCENE := preload("res://scenes/projectiles/lantern_fire.tscn")

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _shoot_cooldown := 0.0

@onready var _visual: AnimatedSprite2D = $Visual
var _current_animation: StringName = "Idle"
var _facing_right: bool = true

func _set_animation(name: StringName) -> void:
	if _current_animation == name:
		return
	_current_animation = name
	_visual.play(name)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		velocity.y = minf(velocity.y + GRAVITY * delta, 500.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < JUMP_VELOCITY * 0.45:
		velocity.y *= 0.45

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * MAX_SPEED, ACCELERATION * delta)
		_facing_right = direction > 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, DECELERATION * delta)

	_visual.flip_h = not _facing_right

	move_and_slide()

	if is_on_floor():
		var desired := "Walk" if direction != 0.0 else "Idle"
		_set_animation(desired)
	else:
		if velocity.y < 0.0:
			_set_animation("Jump")
		else:
			_set_animation("Fall")

	_shoot_cooldown = maxf(_shoot_cooldown - delta, 0.0)
	if Input.is_action_just_pressed("shoot") and _shoot_cooldown <= 0.0:
		_shoot()


func _shoot() -> void:
	_shoot_cooldown = SHOOT_COOLDOWN
	var dir := 1 if _facing_right else -1
	var projectile := PROJECTILE_SCENE.instantiate()
	projectile.setup(dir)
	get_parent().add_child(projectile)
	projectile.global_position = global_position + Vector2(LANTERN_OFFSET.x * dir, LANTERN_OFFSET.y)


func respawn_at(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
