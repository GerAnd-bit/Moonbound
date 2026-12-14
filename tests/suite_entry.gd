extends Node

func _ready() -> void:
	call_deferred("_spawn_suite")


func _spawn_suite() -> void:
	var tests: Array = [
		"res://tests/save_manager_test.gd",
		"res://tests/boss_ai_test.gd",
		"res://tests/victory_audio_test.gd",
		"res://tests/arena_boundary_test.gd",
		"res://tests/arena_restart_test.gd",
	]
	for t in tests:
		var suite: Node = load(t).new()
		add_child(suite)
	get_tree().quit()
