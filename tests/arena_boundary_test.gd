extends Node

const ARENA_SCENE := preload("res://scenes/levels/cave_guardian_arena.tscn")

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
	var arena := ARENA_SCENE.instantiate()
	get_tree().root.add_child(arena)

	var player := arena.get_node("Player") as CharacterBody2D
	var camera := arena.get_node("Player/Camera2D") as Camera2D

	# Visible world X range with 2x zoom camera clamped to [220, 700].
	# Player collision is 12 wide -> half-width 6 -> fully visible range [226, 694].
	var left_limit := 226.0
	var right_limit := 694.0

	# --- Player cannot leave the left boundary ---
	player.global_position = Vector2(100.0, 491.0)
	player.velocity = Vector2.ZERO
	arena._process(0.05)
	_check(player.global_position.x == left_limit, "player clamped to left boundary %s (got %s)" % [str(left_limit), str(player.global_position.x)])
	_check(player.velocity.x == 0.0, "horizontal velocity zeroed at left boundary")

	# --- Player cannot leave the right boundary ---
	player.global_position = Vector2(800.0, 491.0)
	player.velocity = Vector2.ZERO
	arena._process(0.05)
	_check(player.global_position.x == right_limit, "player clamped to right boundary %s (got %s)" % [str(right_limit), str(player.global_position.x)])
	_check(player.velocity.x == 0.0, "horizontal velocity zeroed at right boundary")

	# --- Player is not clamped when inside the visible area ---
	player.global_position = Vector2(460.0, 491.0)
	player.velocity = Vector2.ZERO
	arena._process(0.05)
	_check(player.global_position.x == 460.0, "player position unchanged when inside visible area")

	# --- Player can still jump near both boundaries (X clamping does not
	# interfere with vertical jump movement). Simulate a real frame: player
	# physics then arena clamping. Player is placed at jump height; horizontal
	# velocity pushes into the boundary; X must clamp while Y stays airborne. ---
	var jump_y := 480.0
	player.global_position = Vector2(left_limit, jump_y)
	player.velocity = Vector2(-100.0, 0.0)  # pushed into left boundary mid-jump
	player._physics_process(0.05)
	arena._process(0.05)
	_check(player.global_position.x == left_limit, "mid-jump at left boundary keeps x clamped")
	_check(player.global_position.y < 491.0, "mid-jump at left boundary stays airborne (y not snapped to floor)")

	player.global_position = Vector2(right_limit, jump_y)
	player.velocity = Vector2(100.0, 0.0)  # pushed into right boundary mid-jump
	player._physics_process(0.05)
	arena._process(0.05)
	_check(player.global_position.x == right_limit, "mid-jump at right boundary keeps x clamped")
	_check(player.global_position.y < 491.0, "mid-jump at right boundary stays airborne (y not snapped to floor)")

	# --- Camera remains unchanged (viewport/camera dimensions untouched) ---
	_check(camera.zoom == Vector2(2.0, 2.0), "camera zoom unchanged")
	_check(camera.limit_left == 220 and camera.limit_right == 700, "camera limits unchanged")

	arena.queue_free()

	var all_ok := _failed == 0
	print("")
	print("Arena boundary test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var f := FileAccess.open("user://moonbound_arena_boundary_test_results.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("Arena boundary test results: %d passed, %d failed" % [_passed, _failed])
		for fail in _failures:
			f.store_string("\n  FAILURE: " + fail)
		f.close()
