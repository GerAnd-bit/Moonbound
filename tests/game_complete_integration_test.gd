extends Node

const ARENA_SCENE := preload("res://scenes/levels/cave_guardian_arena.tscn")
const COMPLETE_SCENE_PATH := "res://scenes/main/game_complete.tscn"

var _passed := 0
var _failed := 0
var _failures: PackedStringArray = []


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("PASS: " + msg)
	else:
		_failed += 1
		_failures.append(msg)
		print("FAIL: " + msg)


func _ready() -> void:
	# NOTE: do not cast to `SaveManager`: a stray `class_name SaveManager` in
	# tests shadows the autoload type. Use the autoload node by path instead.
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm == null:
		_check(false, "SaveManager autoload present")
	else:
		_check(true, "SaveManager autoload present")
		# Install a temporary save with full progression so the completion screen
		# reports real SaveManager data (no invented values).
		sm.set_save_path("user://moonbound_gc_test_save.json")
		sm.reset()
		sm.record_level_completion("moon_meadow", 10, 10)
		sm.record_level_completion("whispering_woods", 8, 8)
		sm.record_level_completion("starfall_cave", 10, 10)
		sm.record_boss_victory()

	# Drive the boss to defeat in a real arena instance (deferred so the tree
	# is not in the middle of setting up children).
	var arena: Node = ARENA_SCENE.instantiate()
	get_tree().root.add_child.call_deferred(arena)
	await get_tree().process_frame
	var guardian := arena.get_node("Guardian")
	for i in range(30):
		guardian.take_projectile_hit()

	_check(arena.victory_triggered == true, "arena sets victory_triggered on boss defeat")
	_check(arena.boss_defeated == true, "arena sets boss_defeated on boss defeat")

	# The arena must schedule exactly one transition to the Game Complete scene
	# after the persistent victory track finishes (not immediately).
	var am: Node = get_node_or_null("/root/AudioManager")
	_check(am != null, "AudioManager autoload present after arena defeat")
	if am != null:
		_check(am.music_player != null and am.music_player.playing == true,
			"victory track still playing on persistent AudioManager music player")
		_check(am.music_player.stream != null and am.music_player.stream.loop == false,
			"victory track is non-looping on the persistent player (single playback)")

	# The arena's transition must target the Game Complete scene.
	var arena_script: GDScript = arena.get_script()
	var src := ""
	if arena_script != null and arena_script.source_code != "":
		src = arena_script.source_code
	_check(src.contains("game_complete.tscn"), "arena transitions to the Game Complete scene")

	# Loading the Game Complete scene directly must produce a valid, fully
	# populated screen from the same SaveManager data.
	var gc_packed: PackedScene = load(COMPLETE_SCENE_PATH)
	_check(gc_packed != null, "Game Complete scene loads as a PackedScene")
	var gc = gc_packed.instantiate()
	get_tree().root.add_child.call_deferred(gc)
	await get_tree().process_frame
	await get_tree().process_frame

	var title = gc.get_node_or_null("MenuLayer/UI/TitleLabel")
	_check(title != null and String(title.text) == "JOURNEY COMPLETE",
		"GameComplete title reads JOURNEY COMPLETE")
	var sub = gc.get_node_or_null("MenuLayer/UI/SubtitleLabel")
	_check(sub != null and String(sub.text) == "THE NIGHT IS YOURS",
		"GameComplete subtitle reads THE NIGHT IS YOURS")
	var label = gc.get_node_or_null("MenuLayer/UI/CompletionPanel/CompletionLabel")
	var text := "" if label == null else String(label.text)
	_check(text.contains("Stars: 28/28"), "completion shows real star total 28/28 (got %s)" % text.replace("\n", " | "))
	_check(text.contains("Guardian: Defeated"), "completion shows guardian defeated")
	_check(text.contains("Levels: 3"), "completion shows 3 completed levels")
	var traveler = gc.get_node_or_null("MenuLayer/UI/Traveler")
	_check(traveler != null and traveler.sprite_frames != null and traveler.animation == &"Idle",
		"traveler uses idle frames and Idle animation")
	var bg = gc.get_node_or_null("Background")
	_check(bg != null and bg.texture != null, "GameComplete has a background texture")
	_check(bg != null and bg.texture.resource_path.contains("main_menu_background_clean"),
		"background reuses the approved main menu artwork")
	var mm = gc.get_node_or_null("MenuLayer/UI/MainMenuButton")
	var q = gc.get_node_or_null("MenuLayer/UI/QuitButton")
	_check(mm != null and String(mm.text) == "MAIN MENU", "MAIN MENU button present")
	_check(q != null and String(q.text) == "QUIT", "QUIT button present")
	# Credits section is present in bottom-right and displays the expected wording.
	var credits = gc.get_node_or_null("MenuLayer/UI/CreditsLabel")
	_check(credits != null, "Credits label present on Game Complete screen")
	if credits != null:
		var ctext := String(credits.text)
		_check(not ctext.contains("CREDITS"), "no separate CREDITS heading")
		_check(ctext.contains("Created with love by"), "credits author line present")
		_check(ctext.contains("Andrey German"), "credits author name present")
		_check(credits.modulate.a > 0.0, "credits label is visible (faded in)")
		_check(credits.horizontal_alignment == 2, "credits right-aligned")
		_check(credits.vertical_alignment == 2, "credits bottom-aligned")
	# Buttons must sit fully inside the 960x540 viewport and not overlap.
	# Sizes are set in the scene; verify via the anchored rects after a frame.
	await get_tree().process_frame
	if mm != null and q != null:
		var mmr: Rect2 = mm.get_global_rect()
		var qr: Rect2 = q.get_global_rect()
		_check(mmr.position.y >= 0 and mmr.end.y <= 540, "MAIN MENU fully inside viewport (y=%s..%s)" % [str(mmr.position.y), str(mmr.end.y)])
		_check(qr.position.y >= 0 and qr.end.y <= 540, "QUIT fully inside viewport (y=%s..%s)" % [str(qr.position.y), str(qr.end.y)])
		_check(not mmr.intersects(qr), "MAIN MENU and QUIT do not overlap")
		_check(mmr.position.x >= 0 and mmr.end.x <= 960 and qr.position.x >= 0 and qr.end.x <= 960,
			"buttons fully inside horizontal viewport (mm x=%s..%s q x=%s..%s)" % [str(mmr.position.x), str(mmr.end.x), str(qr.position.x), str(qr.end.x)])

	if is_instance_valid(gc):
		gc.queue_free()
	if is_instance_valid(arena):
		arena.queue_free()

	# Restore the real save path so the test leaves no temp save behind.
	if sm != null:
		sm.set_save_path("user://moonbound_save.json")

	var all_ok := _failed == 0
	print("")
	print("GameComplete integration test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var f := FileAccess.open("user://moonbound_gc_test_results.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("GameComplete integration: %d passed, %d failed" % [_passed, _failed])
		for fail in _failures:
			f.store_string("\n  FAILURE: " + fail)
		f.close()
	get_tree().quit()