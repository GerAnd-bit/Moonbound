extends Node

func _ready() -> void:
	var s := preload("res://scripts/systems/save_manager.gd")
	print("PRELOAD OK: " + str(s))
	get_tree().quit()
