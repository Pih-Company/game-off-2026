extends Node

# @onready var mother: Player = %Mother
# @onready var child: Player = %Child
@onready var players: Array = [%Mother, %Child]

var active_player_idx: int


func _ready() -> void:
    for i in range(len(players)):
        if not players[i].disable_inputs:
            active_player_idx = i
            return


func _update_player():
    for i in len(players):
        players[i].disable_inputs = i != active_player_idx
        players[i]._check_camera()


func _input(event: InputEvent) -> void:
    if event.is_action_pressed("player.shift_model"):
        active_player_idx = (active_player_idx + 1) % len(players)
        _update_player()

