extends Control

@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var new_game_button: Button = $VBoxContainer/NewGameButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var progression_label: Label = $ProgressionPanel/ProgressionLabel
@onready var overwrite_dialog: AcceptDialog = $OverwriteDialog
@onready var moon_glow: ColorRect = $MoonGlow
@onready var title_label: Label = $TitleLabel
@onready var title_shadow: Label = $TitleShadow

var _stars: Array = []


func _ready() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	overwrite_dialog.confirmed.connect(_on_overwrite_accepted)
	_refresh_menu()

	for child in get_children():
		if child is ColorRect and child.name.begins_with("Star"):
			_stars.append(child)

	title_label.modulate.a = 0.0
	title_shadow.modulate.a = 0.0
	var title_tween := create_tween()
	title_tween.set_trans(Tween.TRANS_QUART)
	title_tween.set_ease(Tween.EASE_OUT)
	title_tween.tween_property(title_label, "modulate:a", 1.0, 0.5)
	title_tween.tween_property(title_shadow, "modulate:a", 0.65, 0.5)

	if not continue_button.is_disabled():
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _process(delta: float) -> void:
	var time := Time.get_ticks_msec() / 1000.0

	moon_glow.modulate.a = 0.05 + 0.05 * sin(time * 0.4)

	for i in range(_stars.size()):
		var star: ColorRect = _stars[i]
		var rate := 0.6 + i * 0.55
		var value := 0.3 + 0.7 * sin(time * rate + i * 1.4)
		if value < 0.0:
			value = 0.0
		elif value > 1.0:
			value = 1.0
		star.modulate.a = value


func _refresh_menu() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	var valid: bool = bool(save_manager != null and save_manager.has_valid_save())
	continue_button.visible = true
	continue_button.disabled = not valid
	progression_label.visible = valid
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
	progression_label.text = "Levels: %d/3  Stars: %d/%d  Guardian: %s" % [completed, stars, max_stars, boss_text]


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
