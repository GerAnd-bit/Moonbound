extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini5.txt", FileAccess.WRITE)
	if f == null:
		get_tree().quit()  # actually no quit; just hang
		return
	var s := preload("res://scripts/systems/save_manager.gd")
	if s == null:
		f.store_string("PRELOAD NULL")
		f.close()
		return
	var inst := s.new()
	var has: bool = inst.has_method("set_save_path")
	f.store_string("has_method set_save_path: " + str(has))
	if has:
		inst.set_save_path("user://x.json")
		f.store_string(" set ok; path=" + inst.get_save_path())
	f.close()
