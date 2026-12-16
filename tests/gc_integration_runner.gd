extends Node

# Dedicated runner for the Game Complete integration test. Unlike suite_entry,
# this waits for the asynchronous victory transition (which depends on the
# persistent AudioManager track length) before quitting.
func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var suite = load("res://tests/game_complete_integration_test.gd").new()
	add_child(suite)
	# The test drives the transition and calls quit() when done; fall back to a
	# hard stop if it somehow hangs.
	await get_tree().create_timer(25.0).timeout
	var f := FileAccess.open("user://moonbound_gc_test_results.txt", FileAccess.READ)
	if f != null:
		print(f.get_as_text())
		f.close()
	get_tree().quit()