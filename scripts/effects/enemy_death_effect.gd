extends Node2D

@onready var _visual: AnimatedSprite2D = $Visual


func _ready() -> void:
	add_to_group("enemy_death_effects")
	_visual.animation_finished.connect(_on_animation_finished)
	_visual.play("Burst")


func _on_animation_finished() -> void:
	queue_free()