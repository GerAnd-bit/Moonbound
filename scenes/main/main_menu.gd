extends Node2D

const BACKGROUND_PATH: String = "res://assets/ui/main_menu/main_menu_background_clean.png"

@onready var background: Sprite2D = $Background
@onready var continue_button: Button = $MenuLayer/UI/ButtonColumn/ContinueButton
@onready var new_game_button: Button = $MenuLayer/UI/ButtonColumn/NewGameButton
@onready var quit_button: Button = $MenuLayer/UI/ButtonColumn/QuitButton
@onready var progression_label: Label = $MenuLayer/UI/ProgressionPanel/ProgressionLabel
@onready var overwrite_dialog: AcceptDialog = $MenuLayer/UI/OverwriteDialog
@onready var moon_glow: ColorRect = $MenuLayer/UI/MoonGlow
@onready var title_label: Label = $MenuLayer/UI/TitleLabel
@onready var title_shadow: Label = $MenuLayer/UI/TitleShadow
@onready var traveler: AnimatedSprite2D = $MenuLayer/UI/Traveler

var _stars: Array[ColorRect] = []


func _ready() -> void:
	continue_button.pressed.connect(_on_continue_pressed)
	new_game_button.pressed.connect(_on_new_game_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	overwrite_dialog.confirmed.connect(_on_overwrite_accepted)
	_setup_background()
	_collect_stars()
	if traveler.sprite_frames != null and traveler.sprite_frames.has_animation(&"Idle"):
		traveler.play(&"Idle")
	_refresh_menu()

	title_label.modulate.a = 0.0
	title_shadow.modulate.a = 0.0
	var title_tween := create_tween()
	title_tween.set_trans(Tween.TRANS_QUART)
	title_tween.set_ease(Tween.EASE_OUT)
	title_tween.tween_property(title_label, "modulate:a", 1.0, 0.6)
	title_tween.tween_property(title_shadow, "modulate:a", 0.7, 0.6)

	if not continue_button.is_disabled():
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _setup_background() -> void:
	if background.texture == null:
		background.texture = load(BACKGROUND_PATH)
	if background.texture == null:
		push_error("MainMenu: background texture failed to load.")
		return

	var tex_size: Vector2 = background.texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		push_error("MainMenu: background texture has invalid size.")
		return

	var viewport_size: Vector2 = _get_viewport_size()
	# Cover the viewport with uniform (aspect-preserving) scaling.
	var scale: float = maxf(viewport_size.x / tex_size.x, viewport_size.y / tex_size.y)
	background.scale = Vector2(scale, scale)
	background.position = viewport_size * 0.5
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _get_viewport_size() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp != null:
		return vp.get_visible_rect().size
	return Vector2(960, 540)


func _collect_stars() -> void:
	_stars.clear()
	for child in $MenuLayer/UI.get_children():
		if child is ColorRect and String(child.name).begins_with("Star"):
			_stars.append(child)


func _process(delta: float) -> void:
	var time: float = Time.get_ticks_msec() / 1000.0

	moon_glow.modulate.a = 0.35 + 0.12 * sin(time * 0.4)
	# Very subtle upward drift of the glow layer; does not affect any Control layout.
	moon_glow.position.y = sin(time * 0.3) * 2.0

	for i in range(_stars.size()):
		var star: ColorRect = _stars[i]
		var rate: float = 0.6 + i * 0.55
		var value: float = 0.35 + 0.65 * sin(time * rate + i * 1.4)
		value = clampf(value, 0.0, 1.0)
		star.modulate.a = value


func _refresh_menu() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	var valid: bool = bool(save_manager != null and save_manager.has_valid_save())
	continue_button.visible = true
	continue_button.disabled = not valid
	_update_progression(save_manager)


func _update_progression(save_manager) -> void:
	if save_manager == null:
		progression_label.text = "Save system unavailable"
		return

	var completed: int = save_manager.get_completed_count()
	var stars: int = save_manager.get_total_stars()
	var max_stars: int = save_manager.get_max_possible_stars()
	var boss_text: String = "Not defeated"
	if save_manager.is_boss_defeated():
		boss_text = "Defeated"
	progression_label.text = "Levels: %d/4   Stars: %d/%d   Guardian: %s" % [completed, stars, max_stars, boss_text]


func _on_continue_pressed() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager == null:
		return
	var next_level: String = save_manager.get_next_level()
	if next_level == "":
		return
	get_tree().change_scene_to_file(save_manager.get_level_scene(next_level))


func _on_new_game_pressed() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null and save_manager.has_valid_save():
		overwrite_dialog.popup_centered()
		return
	_start_new_game()


func _on_overwrite_accepted() -> void:
	_start_new_game()


func _start_new_game() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.reset()
	get_tree().change_scene_to_file("res://scenes/levels/moon_meadow.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
