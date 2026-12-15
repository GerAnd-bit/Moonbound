extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini11.txt", FileAccess.WRITE)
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
	for s in ["accepted", "cancel_clicked", "showing_changed", "custom_action"]:
		log += "has_signal(" + s + "): " + str(bool(dlg.has_signal(s))) + "\n"
	get_tree().root.remove_child(menu)
	menu.queue_free()
	f.store_string(log)
	f.close()
