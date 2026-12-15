extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini7.txt", FileAccess.WRITE)
	if f == null:
		return
	var s := preload("res://scripts/systems/save_manager.gd")
	var sm := s.new()
	sm.set_save_path("user://moonbound_mini7_save.json")
	if FileAccess.file_exists("user://moonbound_mini7_save.json"):
		DirAccess.remove_absolute("user://moonbound_mini7_save.json")
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.save()
	var ftext := FileAccess.open("user://moonbound_mini7_save.json", FileAccess.READ)
	var text: String = ""
	if ftext != null:
		text = ftext.get_as_text()
		ftext.close()
	f.store_string("SAVED: " + text)
	f.store_string("\n")
	var sm2 := s.new()
	sm2.set_save_path("user://moonbound_mini7_save.json")
	var ok := sm2.load()
	f.store_string("load ok: " + str(ok))
	f.store_string("\nstars_per_level: " + str(sm2.data["stars_per_level"]))
	f.store_string("\ntotal_stars field: " + str(sm2.data["total_stars"]))
	f.store_string("\nget_total_stars: " + str(sm2.get_total_stars()))
	f.close()
