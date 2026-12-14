extends Node2D

const SPAWN_POSITION := Vector2(64, 156)
const FALL_RECOVERY_Y := 260.0
const LEVEL_RIGHT_BOUNDARY := 1900
const NEXT_LEVEL_SCENE := "res://scenes/levels/whispering_woods.tscn"

@onready var player: MoonboundPlayer = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var star_counter: Label = $CanvasLayer/StarCounter
@onready var exit_hint: Label = $CanvasLayer/ExitHint
@onready var completion_panel: Control = $CanvasLayer/CompletionPanel
@onready var completion_stars: Label = $CanvasLayer/CompletionPanel/StarsCollected

var stars_collected := 0
var total_stars := 0
var level_complete := false
var _exit_hint_timer := 0.0


func _ready() -> void:
	player.respawn_at(SPAWN_POSITION)
	camera.limit_right = LEVEL_RIGHT_BOUNDARY
	camera.limit_bottom = 240
	for star in get_tree().get_nodes_in_group("stars"):
		star.collected.connect(_on_star_collected)
	total_stars = get_tree().get_nodes_in_group("stars").size()
	_update_star_counter()
	exit_hint.visible = false
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_music", "moon_meadow")


func _process(_delta: float) -> void:
	if level_complete:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return

	if player.global_position.y > FALL_RECOVERY_Y or Input.is_action_just_pressed("restart"):
		_respawn_player()

	if _exit_hint_timer > 0.0:
		_exit_hint_timer -= _delta
		if _exit_hint_timer <= 0.0:
			_exit_hint_timer = 0.0
			exit_hint.visible = false


func _on_hazard_body_entered(body: Node2D) -> void:
	if body == player:
		_respawn_player()


func _on_star_collected() -> void:
	stars_collected += 1
	_update_star_counter()


func _on_exit_body_entered(body: Node2D) -> void:
	if body != player or level_complete:
		return

	if stars_collected < total_stars:
		var remaining := total_stars - stars_collected
		exit_hint.text = "Collect all stars to unlock the exit!\nStars remaining: %d" % [remaining]
		exit_hint.visible = true
		_exit_hint_timer = 3.0
		return

	level_complete = true
	player.set_physics_process(false)
	completion_stars.text = "Stars Collected: %d/%d" % [stars_collected, total_stars]
	completion_panel.visible = true

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.record_level_completion("moon_meadow", stars_collected, total_stars)

	# Transition to next level
	var next_scene := load(NEXT_LEVEL_SCENE)
	if next_scene != null:
		# Defer the scene change so CollisionObject nodes are not removed
		# during the physics callback (body_entered) that triggered this handler.
		get_tree().call_deferred("change_scene_to_file", NEXT_LEVEL_SCENE)


func _respawn_player() -> void:
	player.respawn_at(SPAWN_POSITION)


func _update_star_counter() -> void:
	star_counter.text = "Stars: %d/%d" % [stars_collected, total_stars]
