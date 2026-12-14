extends Node

const GUARDIAN_SCENE := preload("res://scenes/enemies/cave_guardian.tscn")
const PLAYER_SCRIPT := preload("res://scripts/player/player.gd")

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


func _make_guardian() -> CaveGuardian:
	var g := GUARDIAN_SCENE.instantiate()
	var player := PLAYER_SCRIPT.new()
	g.player = player
	get_tree().root.add_child(g)   # triggers _ready; places node in tree so get_tree()/get_parent() work
	g.set_process(false)           # we drive _process manually
	return g


func _keep_moving(g: CaveGuardian) -> void:
	# Reset the patrol origin/range so the boss is free to move (not clamped at a boundary).
	g._spawn_x = g.position.x
	g.patrol_range = 9999.0
	g._patrol_target = g.position.x + 200.0
	g._patrol_pausing = false


func _ready() -> void:
	# --- Speed: 3x previous baseline (60 -> 180). Projectile/attack speeds unchanged. ---
	var g := _make_guardian()
	_check(g.patrol_speed == 120.0, "patrol_speed is 2x the previous baseline (120.0)")
	_check(g.projectile_speed == 350.0, "projectile_speed unchanged (350.0)")
	_check(g.fireball_speed == 300.0, "fireball_speed unchanged (300.0)")
	_check(g.hp == 30, "boss HP is 30")

	# --- No initial attack delay: intro patrol duration is zero ---
	_check(g.intro_patrol_duration == 0.0, "intro_patrol_duration is 0 (no initial attack delay)")

	# --- Autonomous movement (pursuit in combat state) ---
	# Boss enters combat immediately on load. Place in IDLE state with player
	# at a distance and verify pursuit movement.
	g._state = CaveGuardian.STATE_IDLE
	g._timer = 999.0  # prevent auto windup during movement check
	g._player.global_position = Vector2(100.0, g.position.y)
	var start_x := g.position.x
	var moved := false
	for i in range(20):
		g._process(0.05)
		if g.position.x != start_x:
			moved = true
		start_x = g.position.x
	_check(moved, "boss moves autonomously toward player in combat state")

	# --- Movement speed is 3x (single step = patrol_speed * delta = 9 px at 0.05s) ---
	_keep_moving(g)
	var x0 := g.position.x
	g._process(0.05)
	_check(abs(abs(g.position.x - x0) - 6.0) < 0.001, "single step moves 120 * 0.05 = 6 px (2x speed)")

	# --- One projectile hit does not stop movement ---
	g.take_projectile_hit()
	_keep_moving(g)
	var xh := g.position.x
	var moved_after_hit := false
	for i in range(20):
		g._process(0.05)
		if g.position.x != xh:
			moved_after_hit = true
		xh = g.position.x
	_check(moved_after_hit, "boss keeps moving after one projectile hit")

	# --- Repeated rapid hits do not stop movement ---
	for i in range(10):
		g.take_projectile_hit()
		g._process(0.05)
	_keep_moving(g)
	var xr := g.position.x
	var moved_rapid := false
	for i in range(20):
		g._process(0.05)
		if g.position.x != xr:
			moved_rapid = true
		xr = g.position.x
	_check(moved_rapid, "boss keeps moving under rapid repeated hits")

	# --- Attack timer continues during hit reaction (never reset/delayed by damage) ---
	g._timer = 0.5
	g._hit_timer = 0.4
	g._process(0.2)
	_check(g._timer < 0.5 and g._timer > 0.29, "attack timer advances during hit and is not reset (got %s)" % str(g._timer))

	# --- Attack alternation remains correct ---
	var g2 := _make_guardian()
	g2._state = CaveGuardian.STATE_WINDUP
	g2._next_attack_is_fireball = false
	g2._on_animation_finished()
	_check(g2._next_attack_is_fireball == true, "attack alternation: first windup -> fireball")
	_check(g2._state == CaveGuardian.STATE_COOLDOWN, "windup finished transitions to cooldown")
	g2._state = CaveGuardian.STATE_WINDUP
	g2._on_animation_finished()
	_check(g2._next_attack_is_fireball == false, "attack alternation: next windup -> stone spit")

	# --- Exactly 30 hits defeat the boss once ---
	var g3 := _make_guardian()
	for i in range(30):
		g3.take_projectile_hit()
	_check(g3.defeated == true, "30 hits defeat the boss once")
	_check(g3.hp == 0, "boss hp reaches 0 after 30 hits")
	# A 31st hit must not change the defeated state (already defeated -> early return)
	g3.take_projectile_hit()
	_check(g3.defeated == true, "defeat state stable after already defeated")

	g.queue_free()
	g2.queue_free()
	g3.queue_free()

	var all_ok := _failed == 0
	print("")
	print("Boss AI test results: %d passed, %d failed" % [_passed, _failed])
	for f in _failures:
		print("  FAILURE: " + f)
	var f := FileAccess.open("user://moonbound_boss_test_results.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("Boss AI test results: %d passed, %d failed" % [_passed, _failed])
		for fail in _failures:
			f.store_string("\n  FAILURE: " + fail)
		f.close()
