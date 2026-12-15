extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini12.txt", FileAccess.WRITE)
	if f == null:
		return
	var log := ""
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	if menu == null:
		f.store_string("menu null\n")
		f.close()
		return
	get_tree().root.add_child(menu)
	var dlg: Node = menu.get_node("OverwriteDialog")
	
	var ok1: bool = false
	var ok2: bool = false
	ok1 = bool(dlg.connect("accepted", Callable(self, "_on_overwrite_accepted")))
	log += "connect('accepted'): " + str(ok1) + "\n"
	ok2 = bool(dlg.connect("cancel_clicked", Callable(self, "_on_cancel_clicked")))
	log += "connect('cancel_clicked'): " + str(ok2) + "\n"
	
	get_tree().root.remove_child(menu)
	menu.queue_free()
	f.store_string(log)
	f.close()


func _on_overwrite_accepted() -> void:
	pass


func _on_cancel_clicked() -> void:
	pass
