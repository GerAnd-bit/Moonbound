extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini4.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("MINI4 READY RAN")
		f.close()
	get_tree().nonexistent_method_call()
