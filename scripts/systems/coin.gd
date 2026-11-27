class_name MoonboundCoin
extends Area2D

signal collected


func _on_body_entered(body: Node2D) -> void:
	if body is MoonboundPlayer:
		collected.emit()
		queue_free()
