class_name SaveManager
extends Node

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH: String = "user://moonbound_save.json"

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
		self._apply_defaults(false)
	_loaded = true
	_valid = ok
	return ok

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
		pass

func _apply_loaded(raw: Dictionary) -> bool:
	if int(raw.get("version", -1)) != SAVE_VERSION:
		return false
	return true

func save() -> void:
	var tmp_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
