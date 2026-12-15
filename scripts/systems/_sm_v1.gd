class_name SaveManager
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
var data: Dictionary = {}
var _loaded: bool = false
var _valid: bool = false

func _ready() -> void:
	pass

func load() -> bool:
	return true
