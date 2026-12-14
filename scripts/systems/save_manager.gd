extends Node

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH: String = "user://moonbound_save.json"

const LEVEL_ORDER: PackedStringArray = [
	"moon_meadow",
	"whispering_woods",
	"starfall_cave",
	"cave_guardian",
]

const LEVEL_SCENES: Dictionary = {
	"moon_meadow": "res://scenes/levels/moon_meadow.tscn",
	"whispering_woods": "res://scenes/levels/whispering_woods.tscn",
	"starfall_cave": "res://scenes/levels/starfall_cave.tscn",
	"cave_guardian": "res://scenes/levels/cave_guardian_arena.tscn",
}

const LEVEL_MAX_STARS: Dictionary = {
	"moon_meadow": 10,
	"whispering_woods": 8,
	"starfall_cave": 10,
	"cave_guardian": 0,
}

var save_path: String = DEFAULT_SAVE_PATH

var data: Dictionary = {
	"version": SAVE_VERSION,
	"completed_levels": [],
	"stars_per_level": {},
	"total_stars": 0,
	"unlocked_levels": ["moon_meadow"],
	"next_level": "moon_meadow",
	"boss_defeated": false,
}

var _loaded: bool = false
var _valid: bool = false


func get_save_path() -> String:
	return save_path


func set_save_path(path: String) -> void:
	save_path = path
	_loaded = false
	_valid = false


func _ready() -> void:
	self.load()


func load() -> bool:
	if _loaded:
		return _valid

	var ok: bool = false
	if FileAccess.file_exists(save_path):
		var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
		if file != null:
			var text: String = file.get_as_text()
			file.close()
			var json: JSON = JSON.new()
			var err: Error = json.parse(text)
			if err == OK:
				var parsed: Dictionary = json.get_data()
				if parsed is Dictionary:
					ok = self._apply_loaded(parsed)

	if not ok:
		_apply_defaults(false)

	_loaded = true
	_valid = ok
	return ok


func has_valid_save() -> bool:
	if not _loaded:
		self.load()
	return _valid


func reset() -> void:
	_loaded = false
	_valid = false
	_apply_defaults(true)


func is_level_completed(level_id: String) -> bool:
	if not _loaded:
		self.load()
	return level_id in data["completed_levels"]


func is_level_unlocked(level_id: String) -> bool:
	if not _loaded:
		self.load()
	return level_id in data["unlocked_levels"]


func get_next_level() -> String:
	if not _loaded:
		self.load()
	return String(data["next_level"])


func get_level_scene(level_id: String) -> String:
	return String(LEVEL_SCENES.get(level_id, "res://scenes/levels/moon_meadow.tscn"))


func get_completed_count() -> int:
	if not _loaded:
		self.load()
	return data["completed_levels"].size()


func get_total_stars() -> int:
	if not _loaded:
		self.load()
	return int(data["total_stars"])


func get_max_possible_stars() -> int:
	var total: int = 0
	for level_id in LEVEL_ORDER:
		total += int(LEVEL_MAX_STARS.get(level_id, 0))
	return total


func is_boss_defeated() -> bool:
	if not _loaded:
		self.load()
	return bool(data["boss_defeated"])


func is_game_complete() -> bool:
	if not bool(data["boss_defeated"]):
		return false
	for level_id in ["moon_meadow", "whispering_woods", "starfall_cave"]:
		if level_id not in data["completed_levels"]:
			return false
	return true


func record_level_completion(level_id: String, stars_collected: int, total_available: int) -> void:
	if not level_id in LEVEL_ORDER:
		return
	if not _loaded:
		self.load()
	if level_id in data["completed_levels"]:
		return

	var max_stars: int = int(LEVEL_MAX_STARS.get(level_id, 0))
	var valid_total: int = max(max_stars, total_available)
	var stars: int = clamp(stars_collected, 0, valid_total)

	var completed: Array = data["completed_levels"]
	completed.append(level_id)
	data["stars_per_level"][level_id] = stars
	_recompute_progress()
	save()


func record_boss_victory() -> void:
	if not _loaded:
		self.load()
	data["boss_defeated"] = true
	save()


func save() -> void:
	if save_path == "":
		return
	var dir: String = save_path.get_base_dir()
	if dir != "" and not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_absolute(dir)

	var tmp_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	DirAccess.rename_absolute(tmp_path, save_path)


func _apply_defaults(should_save: bool) -> void:
	data = {
		"version": SAVE_VERSION,
		"completed_levels": [],
		"stars_per_level": {},
		"total_stars": 0,
		"unlocked_levels": ["moon_meadow"],
		"next_level": "moon_meadow",
		"boss_defeated": false,
	}
	if should_save:
		save()


func _apply_loaded(raw: Dictionary) -> bool:
	if int(raw.get("version", -1)) != SAVE_VERSION:
		return false

	var completed: Array = []
	var raw_completed = raw.get("completed_levels", [])
	if raw_completed is Array:
		for l in raw_completed:
			if l is String and l in LEVEL_ORDER and l not in completed:
				completed.append(l)
	data["completed_levels"] = completed

	data["stars_per_level"] = {}
	var raw_stars = raw.get("stars_per_level", {})
	if raw_stars is Dictionary:
		for level_id in LEVEL_ORDER:
			var max_stars: int = int(LEVEL_MAX_STARS.get(level_id, 0))
			var s = raw_stars.get(level_id, 0)
			if s is int or s is float:
				data["stars_per_level"][level_id] = clamp(int(s), 0, max_stars)

	var total: int = 0
	var completed_array: Array = data["completed_levels"]
	for l in completed_array:
		total += int(data["stars_per_level"].get(l, 0))
	data["total_stars"] = total

	var unlocked: Array = ["moon_meadow"]
	for l in completed_array:
		var idx: int = LEVEL_ORDER.find(l)
		if idx >= 0 and idx + 1 < LEVEL_ORDER.size():
			var next_id: String = LEVEL_ORDER[idx + 1]
			if next_id not in unlocked:
				unlocked.append(next_id)
	data["unlocked_levels"] = unlocked

	var next_level: String = ""
	for l in LEVEL_ORDER:
		if l not in data["completed_levels"]:
			next_level = l
			break
	data["next_level"] = next_level

	var boss = raw.get("boss_defeated", false)
	if boss is bool:
		data["boss_defeated"] = boss
	else:
		data["boss_defeated"] = false

	return true


func _recompute_progress() -> void:
	var total: int = 0
	var completed_array: Array = data["completed_levels"]
	for l in completed_array:
		total += int(data["stars_per_level"].get(l, 0))
	data["total_stars"] = total

	var unlocked: Array = ["moon_meadow"]
	for l in completed_array:
		var idx: int = LEVEL_ORDER.find(l)
		if idx >= 0 and idx + 1 < LEVEL_ORDER.size():
			var next_id: String = LEVEL_ORDER[idx + 1]
			if next_id not in unlocked:
				unlocked.append(next_id)
	data["unlocked_levels"] = unlocked

	var next_level: String = ""
	for l in LEVEL_ORDER:
		if l not in data["completed_levels"]:
			next_level = l
			break
	data["next_level"] = next_level
