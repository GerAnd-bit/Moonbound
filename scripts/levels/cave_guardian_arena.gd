extends Node2D

const BOSS_HP := 30
const PLAYER_MAX_HP := 3
const PLAYER_INVULN_TIME := 1.0
const SPAWN_PROTECTION_TIME := 2.0
const GAME_COMPLETE_SCENE := "res://scenes/main/game_complete.tscn"

# Visible playable screen boundaries in world space. With a 2x zoom camera the
# viewport covers exactly [center - 240, center + 240], and the camera is
# clamped to [limit_left, limit_right] = [220, 700], so the visible world X
# range is [220, 700]. Offset by half the player's collision width (12 px ->
# 6 px) so the player stays fully visible at both edges.
const SCREEN_LEFT := 220.0
const SCREEN_RIGHT := 700.0
const PLAYER_HALF_WIDTH := 6.0

@onready var player: MoonboundPlayer = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var guardian: CaveGuardian = $Guardian
@onready var victory_panel: Control = $CanvasLayer/VictoryPanel
@onready var defeat_panel: Control = $CanvasLayer/DefeatPanel
@onready var player_hud: Control = $CanvasLayer/PlayerHUD
@onready var player_hearts: Control = $CanvasLayer/PlayerHUD/PlayerHearts
@onready var boss_hud: Control = $CanvasLayer/BossHUD
@onready var boss_hp_text: Label = $CanvasLayer/BossHUD/BossHPText
@onready var boss_hp_seg_0: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg0
@onready var boss_hp_seg_1: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg1
@onready var boss_hp_seg_2: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg2
@onready var boss_hp_seg_3: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg3
@onready var boss_hp_seg_4: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg4
@onready var boss_hp_seg_5: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg5
@onready var boss_hp_seg_6: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg6
@onready var boss_hp_seg_7: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg7
@onready var boss_hp_seg_8: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg8
@onready var boss_hp_seg_9: ColorRect = $CanvasLayer/BossHUD/BossHPBar/BossHPBarSeg9

var boss_defeated := false
var victory_triggered := false
var player_defeated := false
var restart_timer := 0.0
var _arena_spawn := Vector2.ZERO

# Player heart sprites
var heart_sprites: Array = []
# Boss health segments
var boss_hp_segments: Array = []


func _ready() -> void:
	# Use 2x zoom so both characters are visually prominent on screen.
	# Frames the combat area between player (left) and guardian (right).
	camera.zoom = Vector2(2.0, 2.0)
	camera.position = Vector2(460, 490)
	camera.limit_left = 220
	camera.limit_right = 700
	camera.limit_top = 350
	camera.limit_bottom = 640

	guardian.hp = BOSS_HP
	_arena_spawn = player.global_position
	guardian.boss_defeated.connect(_on_boss_defeated)
	guardian.hp_changed.connect(_update_boss_hud)

	# Initialize player health and grant temporary spawn protection so the
	# boss cannot immediately damage the player after a full arena restart.
	player.current_hp = PLAYER_MAX_HP
	player.is_invulnerable = true
	player.invuln_timer = SPAWN_PROTECTION_TIME
	player.damaged.connect(_on_player_damaged)

	# Create heart sprites
	_create_heart_sprites()

	# Create boss health segments
	boss_hp_segments = [
		boss_hp_seg_0, boss_hp_seg_1, boss_hp_seg_2, boss_hp_seg_3,
		boss_hp_seg_4, boss_hp_seg_5, boss_hp_seg_6, boss_hp_seg_7,
		boss_hp_seg_8, boss_hp_seg_9,
	]

	# Initialize boss HUD
	_update_boss_hud()

	# Hide overlays
	victory_panel.visible = false
	defeat_panel.visible = false

	# Start arena music
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_music", "guardian_arena")


func _process(delta: float) -> void:
	if victory_triggered:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return

	if player_defeated:
		restart_timer -= delta
		if restart_timer <= 0.0:
			_restart_arena()
		return

	if player.global_position.y > 720.0:
		player.respawn_at(_arena_spawn)

	# Keep the player inside the visible playable screen area so they cannot
	# walk off the left or right edge. Jumping, falling, and platform
	# traversal are unaffected; only horizontal position is clamped at the
	# screen edges, and horizontal velocity is zeroed there so the player
	# rests against the boundary instead of jittering.
	var left_limit := SCREEN_LEFT + PLAYER_HALF_WIDTH
	var right_limit := SCREEN_RIGHT - PLAYER_HALF_WIDTH
	if player.global_position.x < left_limit:
		player.global_position.x = left_limit
		player.velocity.x = 0.0
	elif player.global_position.x > right_limit:
		player.global_position.x = right_limit
		player.velocity.x = 0.0


func _create_heart_sprites() -> void:
	for i in range(PLAYER_MAX_HP):
		var heart = TextureRect.new()
		heart.texture_filter = CanvasItem.TextureFilter.TEXTURE_FILTER_LINEAR
		heart.expand_mode = TextureRect.ExpandMode.EXPAND_IGNORE_SIZE
		heart.size = Vector2(20, 20)
		heart.position = Vector2(i * 24, 0)
		_heart_texture(heart, true)
		player_hearts.add_child(heart)
		heart_sprites.append(heart)


func _heart_texture(target: TextureRect, full: bool = true) -> void:
	var size := 20
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var cx := size / 2.0
	var cy := size / 2.0 + 1.0
	for y in range(size):
		for x in range(size):
			var dx := x - cx
			var dy := y - cy
			var d := dx * dx + dy * dy
			var color := Color(0, 0, 0, 0)
			# Heart shape: two circles meeting at bottom point
			if d < 6.0 and y < cy:
				color = Color(0.9, 0.2, 0.2, 1.0) if full else Color(0.25, 0.1, 0.1, 1)
			elif abs(dx) < 3.0 and y >= cy and y < cy + 4.0:
				color = Color(0.9, 0.2, 0.2, 1.0) if full else Color(0.25, 0.1, 0.1, 1)
			img.set_pixel(x, y, color)
	target.texture = ImageTexture.create_from_image(img)


func _on_player_damaged(new_hp: int) -> void:
	_update_hearts(new_hp)
	if new_hp <= 0:
		_on_player_defeated()


func _update_hearts(hp: int) -> void:
	for i in range(heart_sprites.size()):
		var full := i < hp
		_heart_texture(heart_sprites[i], full)


func _update_boss_hud() -> void:
	var hp := guardian.hp
	var hits_per_segment := 3
	for i in range(boss_hp_segments.size()):
		boss_hp_segments[i].visible = hp > i * hits_per_segment
	boss_hp_text.text = "%d / %d" % [hp, BOSS_HP]


func _on_hazard_body_entered(body: Node2D) -> void:
	if body == player:
		player.respawn_at(_arena_spawn)


func _show_hud(show: bool) -> void:
	player_hud.visible = show
	boss_hud.visible = show


func _on_boss_defeated() -> void:
	if boss_defeated or victory_triggered:
		return
	boss_defeated = true
	victory_triggered = true

	player.set_physics_process(false)
	_show_hud(false)
	victory_panel.visible = true

	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.record_boss_victory()

	# Stop the arena music and play the victory track once through the
	# persistent AudioManager music player. Transition to Game Complete only
	# once the track has finished playing.
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("stop_music")
		var duration := float(am.call("play_victory_track"))
		var timer := get_tree().create_timer(duration, true)
		timer.timeout.connect(_transition_to_game_complete)


func _transition_to_game_complete() -> void:
	get_tree().change_scene_to_file(GAME_COMPLETE_SCENE)


func _on_player_defeated() -> void:
	if player_defeated:
		return
	player_defeated = true

	player.set_physics_process(false)
	guardian.set_process(false)
	guardian.monitoring = false

	# Remove active projectiles
	for projectile in get_tree().get_nodes_in_group("stone_projectiles"):
		projectile.queue_free()
	for projectile in get_tree().get_nodes_in_group("blue_fireball_projectiles"):
		projectile.queue_free()

	_show_hud(false)
	defeat_panel.visible = true
	restart_timer = 3.0


func _restart_arena() -> void:
	# Full arena restart: reload the scene so the encounter is completely
	# fresh. The player returns to the original arena spawn with full HP, the
	# Guardian returns to its original spawn with HP reset to 30 and a fresh
	# AI state, and all active projectiles are removed by the reload.
	get_tree().reload_current_scene()
