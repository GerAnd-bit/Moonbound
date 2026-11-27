extends Node2D

@onready var player: MoonboundPlayer = $Player
@onready var coin_label: Label = $CanvasLayer/HUD/CoinLabel

const SPAWN_POSITION := Vector2(48, 132)
const FALL_RECOVERY_Y := 260.0

var coins_collected := 0


func _ready() -> void:
	player.respawn_at(SPAWN_POSITION)
	for coin: MoonboundCoin in get_tree().get_nodes_in_group("coins"):
		coin.collected.connect(_on_coin_collected)
	_update_hud()


func _process(_delta: float) -> void:
	if player.global_position.y > FALL_RECOVERY_Y or Input.is_action_just_pressed("restart"):
		_respawn_player()


func _on_hazard_body_entered(body: Node2D) -> void:
	if body == player:
		_respawn_player()


func _on_coin_collected() -> void:
	coins_collected += 1
	_update_hud()


func _respawn_player() -> void:
	player.respawn_at(SPAWN_POSITION)


func _update_hud() -> void:
	coin_label.text = "Coins: %d" % coins_collected
