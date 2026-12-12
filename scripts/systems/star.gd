class_name MoonboundStar
extends Area2D

signal collected

const MIN_WIDTH := 0.12
const SPIN_SPEED := 2.0

@onready var visual: Polygon2D = $Visual
@onready var glow: Polygon2D = $Glow

var _base_visual := Vector2.ONE
var _base_glow := Vector2.ONE
var _phase := 0.0


func _ready() -> void:
	_base_visual = visual.scale
	_base_glow = glow.scale


func _process(delta: float) -> void:
	_phase += delta * SPIN_SPEED
	var f := MIN_WIDTH + (1.0 - MIN_WIDTH) * (0.5 + 0.5 * cos(_phase))
	visual.scale = Vector2(_base_visual.x * f, _base_visual.y)
	glow.scale = Vector2(_base_glow.x * f, _base_glow.y)


func _on_body_entered(body: Node2D) -> void:
	if body is MoonboundPlayer:
		collected.emit()
		var am := get_node_or_null("/root/AudioManager")
		if am != null:
			am.call("play_sfx", "collect")
		queue_free()