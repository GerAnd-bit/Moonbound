extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("MINI READY RAN")
		f.close()
