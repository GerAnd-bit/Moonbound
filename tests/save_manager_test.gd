extends Node

const SaveManagerScript := preload("res://scripts/systems/save_manager.gd")

const TEST_SAVE_PATH := "user://moonbound_selftest_save.json"
const DEFAULT_SAVE_PATH := "user://moonbound_save.json"

var _passed := 0
var _failed := 0
var _failures: PackedStringArray = []


func _ready() -> void:
	var marker: FileAccess = FileAccess.open("user://moonbound_test_progress.txt", FileAccess.WRITE)
	if marker != null:
		marker.store_string("STARTED")
		marker.close()
	_cleanup(TEST_SAVE_PATH)
	_cleanup(DEFAULT_SAVE_PATH)

	var root_sm := get_node_or_null("/root/SaveManager")
	if root_sm != null:
		root_sm._loaded = false
		root_sm._valid = false

	_run("new save defaults", "_test_new_save_defaults")
	_run("save and load persistence", "_test_save_and_load_persistence")
	_run("missing save file safe", "_test_missing_save_file")
	_run("malformed save file safe", "_test_malformed_save_file")
	_run("truncated json safe", "_test_truncated_json")
	_run("save version handling", "_test_save_version_handling")
	_run("level unlock order", "_test_level_unlock_order")
	_run("no duplicate completion", "_test_no_duplicate_completion")
	_run("star totals validation", "_test_star_total_validation")
	_run("boss victory persistence", "_test_boss_victory_persistence")
	_run("new game reset", "_test_new_game_reset")
	_run("continue level selection", "_test_continue_level_selection")
	_run("scene loading validation", "_test_scene_loading")
	_test_menu_integration()

	_cleanup(TEST_SAVE_PATH)
	_cleanup(DEFAULT_SAVE_PATH)

	var all_ok: bool = _failed == 0
	print("")
	print("Save system test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var results_file: FileAccess = FileAccess.open("user://moonbound_test_results.txt", FileAccess.WRITE)
	if results_file != null:
		results_file.store_string("Save system test results: %d passed, %d failed" % [_passed, _failed])
		for f in _failures:
			results_file.store_string("\n  FAILURE: " + f)
		results_file.close()


func _cleanup(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _write_text(path: String, text: String) -> void:
	var dir: String = path.get_base_dir()
	if dir != "" and not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_absolute(dir)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(text)
	file.close()


func _run(name: String, test_method: String) -> void:
	var sm: Object = SaveManagerScript.new()
	sm.set_save_path(TEST_SAVE_PATH)
	_cleanup(TEST_SAVE_PATH)
	self.call(test_method, sm)
	_passed += 1
	print("PASS: " + name)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failed += 1
	_failures.append(message)
	print("FAIL: " + message)


func _test_new_save_defaults(sm: Object) -> void:
	var loaded: bool = bool(sm.load())
	_check(loaded == false, "load of missing save should return false")
	_check(sm.get_next_level() == "moon_meadow", "next level should be moon_meadow")
	_check(sm.is_level_unlocked("moon_meadow") == true, "moon_meadow should be unlocked")
	_check(sm.is_level_unlocked("whispering_woods") == false, "whispering_woods should be locked")
	_check(sm.is_level_unlocked("starfall_cave") == false, "starfall_cave should be locked")
	_check(sm.is_level_unlocked("cave_guardian") == false, "cave_guardian should be locked")
	_check(sm.get_completed_count() == 0, "no completed levels")
	_check(sm.get_total_stars() == 0, "zero total stars")
	_check(sm.is_boss_defeated() == false, "boss not defeated")
	_check(sm.is_game_complete() == false, "game not complete")


func _test_save_and_load_persistence(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("whispering_woods", 6, 8)
	sm.save()

	var sm2: Object = SaveManagerScript.new()
	sm2.set_save_path(TEST_SAVE_PATH)
	var loaded2: bool = bool(sm2.load())
	_check(loaded2 == true, "second instance should load the save")
	_check(sm2.is_level_completed("moon_meadow") == true, "moon_meadow completed")
	_check(sm2.is_level_completed("whispering_woods") == true, "whispering_woods completed")
	_check(sm2.is_level_completed("starfall_cave") == false, "starfall_cave not completed")
	_check(sm2.get_total_stars() == 16, "total stars should be 16")
	_check(sm2.get_next_level() == "starfall_cave", "next level should be starfall_cave")
	_check(sm2.is_level_unlocked("starfall_cave") == true, "starfall_cave unlocked")
	_check(sm2.is_level_unlocked("cave_guardian") == false, "cave_guardian still locked")


func _test_missing_save_file(sm: Object) -> void:
	_cleanup(TEST_SAVE_PATH)
	var loaded: bool = bool(sm.load())
	_check(loaded == false, "missing save should not be valid")
	_check(sm.get_next_level() == "moon_meadow", "defaults after missing save")
	_check(sm.get_total_stars() == 0, "zero stars after missing save")


func _test_malformed_save_file(sm: Object) -> void:
	_write_text(TEST_SAVE_PATH, "this is not json {{{")
	var loaded: bool = bool(sm.load())
	_check(loaded == false, "malformed save should not crash or be valid")
	_check(sm.get_next_level() == "moon_meadow", "defaults after malformed save")
	_check(sm.get_total_stars() == 0, "zero stars after malformed save")


func _test_truncated_json(sm: Object) -> void:
	_write_text(TEST_SAVE_PATH, '{"version": 2, "completed_levels": ')
	var loaded: bool = bool(sm.load())
	_check(loaded == false, "truncated json should be treated as invalid")


func _test_save_version_handling(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.save()
	var sm2: Object = SaveManagerScript.new()
	sm2.set_save_path(TEST_SAVE_PATH)
	var loaded2: bool = bool(sm2.load())
	_check(loaded2 == true, "current version save should load")

	_write_text(TEST_SAVE_PATH, '{"version": 1, "completed_levels": ["moon_meadow"]}')
	var sm3: Object = SaveManagerScript.new()
	sm3.set_save_path(TEST_SAVE_PATH)
	var loaded3: bool = bool(sm3.load())
	_check(loaded3 == false, "outdated version should be invalid")
	_check(sm3.get_next_level() == "moon_meadow", "outdated version resets to defaults")


func _test_level_unlock_order(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	_check(sm.is_level_unlocked("whispering_woods") == true, "whispering_woods unlocked after moon_meadow")
	_check(sm.is_level_unlocked("starfall_cave") == false, "starfall_cave still locked")
	_check(sm.get_next_level() == "whispering_woods", "next is whispering_woods")

	sm.record_level_completion("whispering_woods", 8, 8)
	_check(sm.is_level_unlocked("starfall_cave") == true, "starfall_cave unlocked after whispering_woods")
	_check(sm.get_next_level() == "starfall_cave", "next is starfall_cave")

	sm.record_level_completion("starfall_cave", 10, 10)
	_check(sm.is_level_unlocked("cave_guardian") == true, "cave_guardian unlocked after starfall_cave")
	_check(sm.get_next_level() == "cave_guardian", "next is cave_guardian")


func _test_no_duplicate_completion(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("moon_meadow", 5, 10)
	_check(sm.get_completed_count() == 1, "completion recorded once")
	_check(sm.data["completed_levels"].size() == 1, "no duplicate entries in array")
	_check(sm.get_total_stars() == 10, "stars not double counted")


func _test_star_total_validation(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 999, 10)
	_check(sm.data["stars_per_level"]["moon_meadow"] == 10, "stars clamped to level max")
	_check(sm.get_total_stars() == 10, "total stars 10")

	sm.record_level_completion("whispering_woods", -5, 8)
	_check(sm.data["stars_per_level"]["whispering_woods"] == 0, "negative stars clamped to zero")

	sm.record_level_completion("starfall_cave", 10, 10)
	_check(sm.get_total_stars() == 20, "total stars 20 across completed levels")
	_check(sm.get_total_stars() <= sm.get_max_possible_stars(), "total never exceeds max")
	_check(sm.get_max_possible_stars() == 28, "max possible stars is 28")


func _test_boss_victory_persistence(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("whispering_woods", 8, 8)
	sm.record_level_completion("starfall_cave", 10, 10)
	sm.record_boss_victory()
	_check(sm.is_boss_defeated() == true, "boss victory recorded")
	_check(sm.is_game_complete() == true, "game marked complete")
	_check(sm.get_next_level() == "cave_guardian", "next level remains cave_guardian")

	sm.save()
	var sm2: Object = SaveManagerScript.new()
	sm2.set_save_path(TEST_SAVE_PATH)
	var loaded2: bool = bool(sm2.load())
	_check(loaded2 == true, "boss victory persists across load")
	_check(sm2.is_boss_defeated() == true, "boss still defeated")
	_check(sm2.is_game_complete() == true, "game still complete")


func _test_new_game_reset(sm: Object) -> void:
	sm.record_level_completion("moon_meadow", 10, 10)
	sm.record_level_completion("whispering_woods", 8, 8)
	sm.record_boss_victory()
	sm.reset()

	_check(sm.get_completed_count() == 0, "reset clears completions")
	_check(sm.get_total_stars() == 0, "reset clears stars")
	_check(sm.is_boss_defeated() == false, "reset clears boss victory")
	_check(sm.get_next_level() == "moon_meadow", "reset next level is moon_meadow")
	_check(sm.is_level_unlocked("whispering_woods") == false, "reset locks later levels")

	var sm2: Object = SaveManagerScript.new()
	sm2.set_save_path(TEST_SAVE_PATH)
	var loaded2: bool = bool(sm2.load())
	_check(loaded2 == true, "reset persists to disk")
	_check(sm2.get_completed_count() == 0, "disk state is fresh after reset")


func _test_continue_level_selection(sm: Object) -> void:
	_check(sm.get_next_level() == "moon_meadow", "fresh continue target is moon_meadow")
	_check(sm.get_level_scene("moon_meadow") == "res://scenes/levels/moon_meadow.tscn", "moon_meadow scene path")
	_check(sm.get_level_scene("whispering_woods") == "res://scenes/levels/whispering_woods.tscn", "whispering_woods scene path")
	_check(sm.get_level_scene("starfall_cave") == "res://scenes/levels/starfall_cave.tscn", "starfall_cave scene path")
	_check(sm.get_level_scene("cave_guardian") == "res://scenes/levels/cave_guardian_arena.tscn", "cave_guardian scene path")

	sm.record_level_completion("moon_meadow", 10, 10)
	_check(sm.get_next_level() == "whispering_woods", "continue target advances after completion")


func _test_scene_loading(unused) -> void:
	var scenes: PackedStringArray = [
		"res://scenes/main/main_menu.tscn",
		"res://scenes/main/game_complete.tscn",
		"res://scenes/levels/moon_meadow.tscn",
		"res://scenes/levels/whispering_woods.tscn",
		"res://scenes/levels/starfall_cave.tscn",
		"res://scenes/levels/cave_guardian_arena.tscn",
		"res://scenes/player/player.tscn",
	]
	for s in scenes:
		var res = load(s)
		_check(res != null, "scene failed to load: " + s)


func _test_menu_integration() -> void:
	var root_sm: Object = get_node_or_null("/root/SaveManager")
	_check(root_sm != null, "SaveManager autoload available")

	_cleanup(DEFAULT_SAVE_PATH)
	root_sm._loaded = false
	root_sm._valid = false
	_write_text(DEFAULT_SAVE_PATH, "{broken")
	var valid: bool = bool(root_sm.load())
	_check(valid == false, "menu sees malformed default save as invalid")

	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	var cb: Node = menu.get_node("MenuLayer/UI/ButtonColumn/ContinueButton")
	var pl: Node = menu.get_node("MenuLayer/UI/ProgressionPanel/ProgressionLabel")
	_check(cb.is_visible() == false or cb.is_disabled() == true, "continue off without valid save")
	_check(pl.is_visible(), "progression label visible with defaults without valid save")
	_check(pl.text != "", "progression label shows info")
	get_tree().root.remove_child(menu)
	menu.queue_free()

	root_sm.reset()
	menu = load("res://scenes/main/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	cb = menu.get_node("MenuLayer/UI/ButtonColumn/ContinueButton")
	pl = menu.get_node("MenuLayer/UI/ProgressionPanel/ProgressionLabel")
	_check(cb.is_visible() == true and cb.is_disabled() == false, "continue on with valid save")
	_check(pl.is_visible(), "progression label visible with valid save")
	_check(pl.text != "", "progression label shows info")
	get_tree().root.remove_child(menu)
	menu.queue_free()

	root_sm._loaded = false
	root_sm._valid = false
	_cleanup(DEFAULT_SAVE_PATH)
