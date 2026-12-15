extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini3.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("MINI3")
		f.close()
	var f2 := FileAccess.open("C:/Users/4113g/AppData/Local/Temp/kilo/mini3_abs.txt", FileAccess.WRITE)
	if f2 != null:
		f2.store_string("MINI3 ABS")
		f2.close()
	get_tree().quit()
