extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini9.txt", FileAccess.WRITE)
	if f == null:
		return
	var root_sm: Object = get_node_or_null("/root/SaveManager")
	
	var log := ""
	
	_cleanup_user("user://moonbound_save.json")
	root_sm._loaded = false
	root_sm._valid = false
	var fw := FileAccess.open("user://moonbound_save.json", FileAccess.WRITE)
	if fw != null:
		fw.store_string("{broken")
		fw.close()
	var valid: bool = bool(root_sm.load())
	log += "state1 valid: " + str(valid) + " has_valid: " + str(bool(root_sm.has_valid_save())) + "\n"
	
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	var cb: Node = menu.get_node("VBoxContainer/ContinueButton")
	var pl: Node = menu.get_node("VBoxContainer/ProgressionLabel")
	log += "state1 cb.visible: " + str(bool(cb.visible)) + " cb.disabled: " + str(bool(cb.disabled)) + "\n"
	log += "state1 pl.visible: " + str(bool(pl.visible)) + " pl.is_visible: " + str(bool(pl.is_visible())) + "\n"
	get_tree().root.remove_child(menu)
	menu.queue_free()
	
	root_sm.reset()
	valid = bool(root_sm.has_valid_save())
	log += "state2 has_valid: " + str(valid) + "\n"
	menu = load("res://scenes/main/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	cb = menu.get_node("VBoxContainer/ContinueButton")
	pl = menu.get_node("VBoxContainer/ProgressionLabel")
	log += "state2 cb.visible: " + str(bool(cb.visible)) + " cb.disabled: " + str(bool(cb.disabled)) + "\n"
	log += "state2 pl.visible: " + str(bool(pl.visible)) + " pl.is_visible: " + str(bool(pl.is_visible())) + " pl.text: [" + pl.text + "]\n"
	get_tree().root.remove_child(menu)
	menu.queue_free()
	
	f.store_string(log)
	f.close()


func _cleanup_user(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
