class_name WinZone
extends Area2D

@export var win_screen: CanvasLayer
@export var win_audios: Array[AudioStream]
@export var audio_player: AudioStreamPlayer

var timer: Timer


func _ready() -> void:
    collision_layer = 0
    collision_mask = 8  # Torso/Head layer
    monitorable = false
    body_entered.connect(_on_body_entered)

    timer = Timer.new()
    timer.wait_time = 5.0
    timer.one_shot = true
    timer.timeout.connect(_on_timer_timeout)
    add_child(timer)


func _on_timer_timeout() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene.call_deferred()


func _on_body_entered(_body: Node2D) -> void:
    print("You won!")
    if win_screen:
        win_screen.visible = true

    if win_audios:
        for win_audio in win_audios:
            audio_player.stream = win_audio
            audio_player.play()

    timer.start()
