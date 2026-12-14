extends Control

@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var new_game_button: Button = $VBoxContainer/NewGameButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var progression_label: Label = $VBoxContainer/ProgressionLabel
@onready var overwrite_dialog: AcceptDialog = $OverwriteDialog

func _ready() -> void:
	new_game_button.grab_focus()
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	overwrite_dialog.connect("confirmed", Callable(self, "_on_overwrite_accepted"))
	_refresh_menu()


func _refresh_menu() -> void:
	var save_manager := get_node_or_null("/root/SaveManager")
	var valid: bool = bool(save_manager != null and save_manager.has_valid_save())
	continue_button.visible = valid
	continue_button.disabled = not valid
	_update_progression(save_manager)


func _update_progression(save_manager) -> void:
	if save_manager == null:
		progression_label.text = ""
		return

	var completed: int = save_manager.get_completed_count()
	var stars: int = save_manager.get_total_stars()
	var max_stars: int = save_manager.get_max_possible_stars()
	var boss_text: String
	if save_manager.is_boss_defeated():
		boss_text = "Defeated"
	else:
		boss_text = "Not defeated"
	progression_label.text = "Levels: %d/3  Stars: %d/%d  Cave Guardian: %s" % [completed, stars, max_stars, boss_text]
	progression_label.visible = save_manager.has_valid_save()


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
