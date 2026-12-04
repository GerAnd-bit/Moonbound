extends Area2D


func _ready() -> void:
	var level := get_parent()
	if level != null and level.has_method("_on_hazard_body_entered"):
		body_entered.connect(level._on_hazard_body_entered)