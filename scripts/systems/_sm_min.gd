class_name SaveManager
extends Node

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH: String = "user://moonbound_save.json"

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}
var _loaded: bool = false
var _valid: bool = false

func _ready() -> void:
	pass

func load() -> bool:
	return true
