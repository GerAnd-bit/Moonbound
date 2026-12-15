extends Node

func _ready() -> void:
	var s := preload("res://scripts/systems/_sm_min.gd")
	print("PRELOAD OK: " + str(s))
	get_tree().quit()
