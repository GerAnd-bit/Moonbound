extends Node

func _ready() -> void:
	var f := FileAccess.open("C:/Users/4113g/AppData/Local/Temp/kilo/mini_result.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("MINI OK")
		f.close()
	get_tree().quit()
