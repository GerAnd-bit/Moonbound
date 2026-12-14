extends Node

const ARENA_SCENE := preload("res://scenes/levels/cave_guardian_arena.tscn")

const SPAWN_PROTECTION_TIME := 2.0
const BOSS_HP := 30
const PLAYER_MAX_HP := 3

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

	var player := arena.get_node("Player") as MoonboundPlayer
	var guardian := arena.get_node("Guardian") as CaveGuardian

	# Original arena spawn positions (from cave_guardian_arena.tscn).
	var player_spawn := Vector2(226.0, 491.0)
	var guardian_spawn := Vector2(682.0, 488.0)

	# --- Fresh arena state after load (equivalent to a full restart) ---
	_check(player.global_position == player_spawn, "player at original arena spawn %s" % [str(player_spawn)])
	_check(player.current_hp == PLAYER_MAX_HP, "player full HP %d" % [PLAYER_MAX_HP])
	_check(guardian.global_position == guardian_spawn, "guardian at original spawn %s" % [str(guardian_spawn)])
	_check(guardian.hp == BOSS_HP, "guardian HP reset to %d" % [BOSS_HP])
	_check(guardian.defeated == false, "guardian not defeated on fresh load")
	_check(guardian._state == CaveGuardian.STATE_INTRO_PATROL, "guardian AI state reset to intro patrol")

	# --- Spawn protection: 2 seconds of invulnerability ---
	_check(player.is_invulnerable == true, "player spawn-protected (invulnerable) after load")
	_check(abs(player.invuln_timer - SPAWN_PROTECTION_TIME) < 0.001, "spawn protection timer is 2.0s (got %s)" % str(player.invuln_timer))

	# --- Boss cannot damage during spawn protection ---
	var hp_before := player.current_hp
	player.take_damage(1)
	_check(player.current_hp == hp_before, "boss damage blocked during spawn protection (hp stayed %d)" % [hp_before])

	# --- After protection expires, boss damage works normally ---
	player.is_invulnerable = false
	player.invuln_timer = 0.0
	player.take_damage(1)
	_check(player.current_hp == hp_before - 1, "boss damage applies after spawn protection expires (hp %d)" % [player.current_hp])

	# --- Non-lethal boss damage never teleports the player ---
	player.is_invulnerable = false
	player.invuln_timer = 0.0
	var pos_before := player.global_position
	player.take_damage(1)
	_check(player.global_position == pos_before, "non-lethal damage does not teleport player (stayed at %s)" % [str(pos_before)])
	_check(player.current_hp == hp_before - 2, "non-lethal damage applied (hp %d)" % [player.current_hp])

	# --- Arena boundaries remain functional (also covered by arena_boundary_test) ---
	var left_limit := 226.0
	var right_limit := 694.0
	player.global_position = Vector2(100.0, 491.0)
	player.velocity = Vector2.ZERO
	arena._process(0.05)
	_check(player.global_position.x == left_limit, "player clamped to left boundary %s" % [str(left_limit)])
	player.global_position = Vector2(800.0, 491.0)
	player.velocity = Vector2.ZERO
	arena._process(0.05)
	_check(player.global_position.x == right_limit, "player clamped to right boundary %s" % [str(right_limit)])

	# --- Player death triggers full arena restart state ---
	player.current_hp = 0
	arena._on_player_defeated()
	_check(arena.player_defeated == true, "player death sets player_defeated flag")
	_check(player.is_physics_processing() == false, "player physics process disabled on death")
	_check(guardian.is_processing() == false, "guardian process disabled on death")

	arena.queue_free()

	var all_ok := _failed == 0
	print("")
	print("Arena restart test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var f := FileAccess.open("user://moonbound_arena_restart_test_results.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("Arena restart test results: %d passed, %d failed" % [_passed, _failed])
		for fail in _failures:
			f.store_string("\n  FAILURE: " + fail)
		f.close()
