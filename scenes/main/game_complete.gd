extends Control

@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton

func _ready() -> void:
	main_menu_button.grab_focus()
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
