extends Node

func _ready() -> void:
	var f := FileAccess.open("user://moonbound_mini6.txt", FileAccess.WRITE)
	if f == null:
		return
	var s := preload("res://scripts/systems/save_manager.gd")
	var sm := s.new()
	sm.set_save_path("user://moonbound_mini6_save.json")
	if FileAccess.file_exists("user://moonbound_mini6_save.json"):
		DirAccess.remove_absolute("user://moonbound_mini6_save.json")
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("whispering_woods", 6, 8)
	sm.save()
	var sm2 := s.new()
	sm2.set_save_path("user://moonbound_mini6_save.json")
	var ok := sm2.load()
	f.store_string("load ok: " + str(ok))
	f.store_string("\ntotal: " + str(sm2.get_total_stars()))
	f.store_string("\nnext: " + sm2.get_next_level())
	f.store_string("\ncompleted: " + str(sm2.get_completed_count()))
	f.store_string("\nstars mm: " + str(sm2.data["stars_per_level"]["moon_meadow"]))
	f.store_string("\nstars ww: " + str(sm2.data["stars_per_level"]["whispering_woods"]))
	f.close()
