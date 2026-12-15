extends Node

func _ready() -> void:
	var f := FileAccess.open("C:/Users/4113g/AppData/Local/Temp/kilo/sm_result.txt", FileAccess.WRITE)
	if f == null:
		get_tree().quit()
		return
	var s := preload("res://scripts/systems/save_manager.gd")
	if s == null:
		f.store_string("PRELOAD FAIL")
	else:
		f.store_string("PRELOAD OK")
	f.close()
	get_tree().quit()
