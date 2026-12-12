extends Node2D

@onready var sprite: AnimatedSprite2D = $CaveGuardian
@onready var label: Label = $UI/AnimationLabel

const ANIMATIONS: PackedStringArray = ["idle", "move", "attack", "hit", "defeat"]

func _ready() -> void:
	sprite.play("idle")
	_update_label()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: _play(0)
			KEY_2: _play(1)
			KEY_3: _play(2)
			KEY_4: _play(3)
			KEY_5: _play(4)

func _play(index: int) -> void:
	var anim: String = ANIMATIONS[index]
	sprite.play(anim)
	_update_label()

func _update_label() -> void:
	label.text = "Animation: " + sprite.animation + "   (press 1-5 to switch)"
