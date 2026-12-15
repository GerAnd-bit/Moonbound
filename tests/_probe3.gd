extends Node

func _ready() -> void:
	var s := preload("res://scripts/systems/save_manager.gd")
	var f := FileAccess.open("C:/Users/4113g/AppData/Local/Temp/kilo/sm_result.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("PRELOAD OK: " + str(s))
		f.close()
	get_tree().quit()
