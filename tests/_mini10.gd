extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini10.txt", FileAccess.WRITE)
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
	log += "dlg type: " + str(dlg.get_class()) + "\n"
	var has_signal: bool = bool(dlg.has_signal("accepted"))
	log += "has accepted signal: " + str(has_signal) + "\n"
	var ok: bool = false
	if has_signal:
		ok = bool(dlg.connect("accepted", Callable(self, "_on_overwrite_accepted")))
	log += "connect ok: " + str(ok) + "\n"
	get_tree().root.remove_child(menu)
	menu.queue_free()
	f.store_string(log)
	f.close()


func _on_overwrite_accepted() -> void:
	pass
