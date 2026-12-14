extends Area2D

class_name CaveGuardian

# Cave Guardian boss AI. Winds up via the existing "attack" animation, then
# spits 2-3 stone fragments in ballistic arcs toward the player. Reuses the
# existing player respawn mechanism for damage (no new health system).

const STATE_INTRO_PATROL := 3
const STATE_IDLE := 0
const STATE_WINDUP := 1
const STATE_COOLDOWN := 2
const STATE_PREPARE := 4

signal boss_defeated
signal hp_changed

@export var attack_cooldown := 0.4
@export var projectile_speed := 350.0
@export var fireball_speed := 300.0
@export var projectile_gravity := 200.0
@export var projectile_count := 3
@export var spread_radians := 0.5
@export var player: Node2D
@export var hp := 30

# Patrol movement - slow, deliberate horizontal pacing around spawn.
@export var patrol_range := 50.0
@export var patrol_speed := 120.0
@export var patrol_pause_min := 1.0
@export var patrol_pause_max := 2.5

# Arena-specific horizontal movement limits (set per-instance in arena scene).
# Left/right bounds the boss may not cross, regardless of patrol target.
@export var movement_min_x: float = -1e10
@export var movement_max_x: float = 1e10

# Intro patrol - duration before combat begins. Zero means the boss starts
# its normal autonomous attack behavior immediately on arena load.
@export var intro_patrol_duration := 0.0

var _state := STATE_INTRO_PATROL
var _timer := 0.0
var _hit_timer := 0.0
var _defeat_timer := 0.0
var _facing_right := true
var defeated := false
var _next_attack_is_fireball := false
var _player: Node2D = null

# Patrol state
var _patrol_timer := 0.0
var _patrol_target := 0.0
var _patrol_pausing := false
var _spawn_x := 0.0

# Intro state
var _intro_timer := 0.0

@onready var _visual: AnimatedSprite2D = $Visual
@onready var _muzzle: Marker2D = $Muzzle

const PROJECTILE_SCENE := preload("res://scenes/projectiles/stone_fragment.tscn")
const PROJECTILE_FIREBALL_SCENE := preload("res://scenes/projectiles/blue_fireball.tscn")
const DEATH_EFFECT := preload("res://scenes/effects/enemy_death_effect.tscn")


func _ready() -> void:
	_player = player
	if _player == null:
		var parent := get_parent()
		if parent != null:
			_player = parent.get_node_or_null("Player")
	if _player == null:
		_player = _find_player(get_tree().get_root())
	_visual.play("idle")
	_state = STATE_INTRO_PATROL
	_intro_timer = intro_patrol_duration
	_update_facing()
	_visual.animation_finished.connect(_on_animation_finished)
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_spawn_x = position.x
	_pick_patrol_target()


func _process(delta: float) -> void:
	if defeated:
		_defeat_timer -= delta
		if _defeat_timer <= 0.0:
			queue_free()
		return

	# Attack cooldown always advances, independent of projectile hits.
	# A hit must never reset or freeze the Guardian's autonomous attack cycle.
	if _timer > 0.0:
		_timer -= delta

	# Visual hit reaction (flinch). Movement and attack timers continue; only
	# the visual is affected. The boss never enters a stationary hit state, so
	# incoming attacks never interrupt its autonomous movement or attack schedule.
	if _hit_timer > 0.0:
		_hit_timer -= delta
		if _hit_timer <= 0.0:
			_hit_timer = 0.0

	match _state:
		STATE_INTRO_PATROL:
			if _hit_timer <= 0.0 and _visual.animation != "idle":
				_visual.play("idle")
			_update_facing()
			_update_patrol(delta)
			_intro_timer -= delta
			if _intro_timer <= 0.0:
				_state = STATE_PREPARE
				_visual.play("attack")
		STATE_PREPARE:
			_update_facing()
		STATE_IDLE:
			if _hit_timer <= 0.0 and _visual.animation != "idle":
				_visual.play("idle")
			_update_facing()
			_update_pursuit(delta)
			if _timer <= 0.0:
				_state = STATE_WINDUP
				_visual.play("attack")
		STATE_WINDUP:
			_update_facing()
		STATE_COOLDOWN:
			if _hit_timer <= 0.0 and _visual.animation != "idle":
				_visual.play("idle")
			_update_facing()
			if _timer <= 0.0:
				_state = STATE_IDLE
				_timer = attack_cooldown + randf_range(-0.2, 0.2)


func _update_facing() -> void:
	var p := _player
	if p == null:
		return
	var dir := p.global_position.x - global_position.x
	if dir != 0:
		_facing_right = dir > 0
		_visual.flip_h = _facing_right


func _update_patrol(delta: float) -> void:
	if _patrol_pausing:
		_patrol_timer -= delta
		if _patrol_timer <= 0.0:
			_patrol_pausing = false
			_pick_patrol_target()
		return

	var diff := _patrol_target - position.x
	if abs(diff) < 4.0:
		_patrol_pausing = true
		_patrol_timer = randf_range(patrol_pause_min, patrol_pause_max)
		return

	var step := patrol_speed * delta
	if diff < 0.0:
		step = -step
	position.x += step

	# Clamp to patrol bounds so the boss never leaves its zone.
	var min_x := _spawn_x - patrol_range
	var max_x := _spawn_x + patrol_range
	position.x = clamp(position.x, min_x, max_x)

	# Clamp to arena-specific movement limits so the boss stays within camera view.
	position.x = clamp(position.x, movement_min_x, movement_max_x)


func _pick_patrol_target() -> void:
	var offset := randf_range(-patrol_range, patrol_range)
	_patrol_target = _spawn_x + offset


func _update_pursuit(delta: float) -> void:
	var p := _player
	if p == null:
		return
	var diff := p.global_position.x - position.x
	if abs(diff) < 2.0:
		return  # Stop close to player
	var step := patrol_speed * delta
	if diff < 0.0:
		step = -step
	position.x += step

	# Clamp to arena-specific movement limits so the boss stays within camera view.
	position.x = clamp(position.x, movement_min_x, movement_max_x)


func _find_player(node: Node) -> Node:
	if node is MoonboundPlayer:
		return node
	for child in node.get_children():
		var found := _find_player(child)
		if found != null:
			return found
	return null


func _on_animation_finished() -> void:
	if _state == STATE_WINDUP:
		var am := get_node_or_null("/root/AudioManager")
		if am != null:
			am.call("play_sfx", "windup")
		if _next_attack_is_fireball:
			_fire_fireball()
		else:
			_fire_spit()
		_next_attack_is_fireball = not _next_attack_is_fireball
		_state = STATE_COOLDOWN
		_timer = attack_cooldown
	elif _state == STATE_PREPARE:
		_state = STATE_IDLE
		_timer = attack_cooldown + randf_range(-0.2, 0.2)


func _fire_spit() -> void:
	if defeated:
		return
	var target := global_position
	if _player != null:
		target = _player.global_position
	var muzzle_offset := _muzzle.position
	if not _visual.flip_h:
		muzzle_offset.x = -muzzle_offset.x
	var muzzle_pos := global_position + muzzle_offset
	var count := randi_range(2, clamp(projectile_count, 2, 3))
	for i in range(count):
		var projectile := PROJECTILE_SCENE.instantiate()
		projectile.projectile_gravity = projectile_gravity
		var dir := (target - muzzle_pos).normalized()
		dir = dir.rotated(randf_range(-spread_radians, spread_radians))
		var spd := projectile_speed + randf_range(-25.0, 25.0)
		projectile.velocity = dir * spd
		projectile.global_position = muzzle_pos
		get_parent().add_child(projectile)


func _fire_fireball() -> void:
	if defeated:
		return
	var target := global_position
	if _player != null:
		target = _player.global_position
	var muzzle_offset := _muzzle.position
	if not _visual.flip_h:
		muzzle_offset.x = -muzzle_offset.x
	var muzzle_pos := global_position + muzzle_offset
	var projectile := PROJECTILE_FIREBALL_SCENE.instantiate()
	# Aim horizontally at the player's launch-time position with a slight
	# vertical adjustment. No homing after launch.
	var dir := Vector2(1.0, 0.0) if _facing_right else Vector2(-1.0, 0.0)
	var dy := target.y - muzzle_pos.y
	if abs(dy) > 4.0:
		dir.y = clamp(dy / 80.0, -0.3, 0.3)
		dir = dir.normalized()
	projectile.velocity = dir * fireball_speed
	projectile.global_position = muzzle_pos
	get_parent().add_child(projectile)


func _on_body_entered(body: Node2D) -> void:
	if defeated:
		return
	if body is MoonboundPlayer:
		body.take_damage(1)


func _on_area_entered(area: Area2D) -> void:
	if defeated:
		return
	if area.is_in_group("lantern_fire_projectiles"):
		area.call_deferred("queue_free")


func take_projectile_hit() -> void:
	if defeated:
		return
	hp -= 1
	hp_changed.emit()
	if hp <= 0:
		_defeat()
	else:
		_hit_timer = 0.4
		# Only flinch visually when not mid-attack-animation, so a hit never
		# interrupts an in-flight windup and prevents _on_animation_finished
		# from launching the projectile.
		if _state != STATE_WINDUP and _state != STATE_PREPARE:
			_visual.play("hit")


func _defeat() -> void:
	defeated = true
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	_visual.play("defeat")
	_defeat_timer = 1.0
	var effect := DEATH_EFFECT.instantiate()
	var parent := get_parent()
	if parent != null:
		parent.add_child(effect)
	effect.global_position = global_position

	# Clean up existing projectiles safely.
	for projectile in get_tree().get_nodes_in_group("stone_projectiles"):
		projectile.queue_free()
	for projectile in get_tree().get_nodes_in_group("blue_fireball_projectiles"):
		projectile.queue_free()
	for impact in get_tree().get_nodes_in_group("stone_impacts"):
		impact.queue_free()

	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_sfx", "defeat")

	boss_defeated.emit()


# Reset the Guardian to a fresh encounter state, used when the player respawns
# after defeat without reloading the whole arena scene.
func reset() -> void:
	defeated = false
	hp = 30
	_state = STATE_IDLE
	_timer = attack_cooldown + randf_range(-0.2, 0.2)
	_hit_timer = 0.0
	_next_attack_is_fireball = false
	set_process(true)
	monitoring = true
	collision_layer = 1
	collision_mask = 1
	_visual.play("idle")
	_update_facing()
