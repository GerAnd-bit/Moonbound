extends Node2D

const BACKGROUND_PATH: String = "res://assets/ui/main_menu/main_menu_background_clean.png"
const TRAVELER_FRAMES_PATH: String = "res://scenes/player/idle_frames.tres"

@onready var background: Sprite2D = $Background
@onready var ui: Control = $MenuLayer/UI
@onready var traveler: AnimatedSprite2D = $MenuLayer/UI/Traveler
@onready var completion_label: Label = $MenuLayer/UI/CompletionPanel/CompletionLabel
@onready var credits_label: Label = $MenuLayer/UI/CreditsLabel
@onready var main_menu_button: Button = $MenuLayer/UI/MainMenuButton
@onready var quit_button: Button = $MenuLayer/UI/QuitButton
@onready var moon_glow: ColorRect = $MenuLayer/UI/MoonGlow

var _stars: Array[ColorRect] = []


func _ready() -> void:
	_setup_background()
	_setup_traveler()
	_connect_buttons()
	_collect_stars()
	_refresh_completion()

	# Fade the UI in from the top for a cinematic entrance.
	ui.modulate.a = 0.0
	var ui_tween := create_tween()
	ui_tween.set_trans(Tween.TRANS_QUART)
	ui_tween.set_ease(Tween.EASE_OUT)
	ui_tween.tween_property(ui, "modulate:a", 1.0, 0.8)

	# Fade in the credits subtitle with a subtle, secondary animation.
	credits_label.text = "Created with love by\nAndrey German"
	var credits_tween := create_tween()
	credits_tween.set_trans(Tween.TRANS_QUART)
	credits_tween.set_ease(Tween.EASE_OUT)
	credits_tween.tween_property(credits_label, "modulate:a", 1.0, 1.0)

	# Meadow.ogg plays continuously while the ending screen and credits are
	# displayed.
	var am := get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_music("moon_meadow")

	# Highlight the primary action (MAIN MENU) for clear keyboard focus.
	main_menu_button.grab_focus()


func _setup_background() -> void:
	if background.texture == null:
		background.texture = load(BACKGROUND_PATH)
	if background.texture == null:
		push_error("GameComplete: background texture failed to load.")
		return

	var tex_size: Vector2 = background.texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		push_error("GameComplete: background texture has invalid size.")
		return

	var viewport_size: Vector2 = _get_viewport_size()
	# Cover the viewport with uniform (aspect-preserving) scaling, like the main menu.
	var scale: float = maxf(viewport_size.x / tex_size.x, viewport_size.y / tex_size.y)
	background.scale = Vector2(scale, scale)
	background.position = viewport_size * 0.5
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _get_viewport_size() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp != null:
		return vp.get_visible_rect().size
	return Vector2(960, 540)


func _setup_traveler() -> void:
	if traveler.sprite_frames == null:
		var frames = load(TRAVELER_FRAMES_PATH)
		if frames != null:
			traveler.sprite_frames = frames
	if traveler.sprite_frames != null and traveler.sprite_frames.has_animation(&"Idle"):
		traveler.play(&"Idle")


func _connect_buttons() -> void:
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _collect_stars() -> void:
	_stars.clear()
	for child in ui.get_children():
		if child is ColorRect and String(child.name).begins_with("Star"):
			_stars.append(child)


func _process(delta: float) -> void:
	var time: float = Time.get_ticks_msec() / 1000.0

	# Gentle moon glow pulse; does not affect any Control layout.
	moon_glow.modulate.a = 0.30 + 0.10 * sin(time * 0.4)
	moon_glow.position.y = sin(time * 0.3) * 2.0

	# Subtle star twinkle.
	for i in range(_stars.size()):
		var star: ColorRect = _stars[i]
		var rate: float = 0.6 + i * 0.55
		var value: float = 0.35 + 0.65 * sin(time * rate + i * 1.4)
		star.modulate.a = clampf(value, 0.0, 1.0)


func _refresh_completion() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager == null:
		completion_label.text = "Journey completed.\nSave system unavailable."
		return

	var completed: int = save_manager.get_completed_count()
	var stars: int = save_manager.get_total_stars()
	var max_stars: int = save_manager.get_max_possible_stars()
	var guardian: String = "Not defeated"
	if save_manager.is_boss_defeated():
		guardian = "Defeated"

	completion_label.text = "JOURNEY COMPLETE\n" \
		+ "Levels: %d   Stars: %d/%d   Guardian: %s\n" % [completed, stars, max_stars, guardian] \
		+ "The night is yours, traveler. The way home is open."


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()