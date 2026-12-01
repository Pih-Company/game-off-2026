extends Node

# @onready var mother: Player = %Mother
# @onready var child: Player = %Child
@onready var players: Array = [%Mother, %Child]

var active_player_idx: int


func _ready() -> void:
    for i in range(len(players)):
        if not players[i].disable_inputs:
            active_player_idx = i
            break
    # The rooms join their group in their own _ready, which runs after this one
    _update_room_camera.call_deferred()


func _update_player():
    for i in len(players):
        players[i].disable_inputs = i != active_player_idx
        players[i]._check_camera()
    _update_room_camera()


func _update_room_camera() -> void:
    var room_camera := get_tree().get_first_node_in_group("room_camera") as RoomCamera
    if room_camera != null:
        room_camera.set_target(players[active_player_idx].torso)


func _input(event: InputEvent) -> void:
    if event.is_action_pressed("player.shift_model"):
        active_player_idx = (active_player_idx + 1) % len(players)
        _update_player()
