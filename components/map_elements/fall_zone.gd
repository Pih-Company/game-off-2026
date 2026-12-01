class_name FallZone
extends Area2D

## If fall, restart.


# func _ready() -> void:
#     collision_layer = 0
#     collision_mask = 8  # Torso/Head layer
#     monitorable = false
#     body_entered.connect(_on_body_entered)


# func _on_body_entered(_body: Node2D) -> void:
#     get_tree().paused = false
#     get_tree().reload_current_scene.call_deferred()

@export var audios: Array[AudioStream]
@export var audio_player: AudioStreamPlayer

var timer: Timer


func _ready() -> void:
    collision_layer = 0
    collision_mask = 8  # Torso/Head layer
    monitorable = false
    body_entered.connect(_on_body_entered)

    timer = Timer.new()
    timer.wait_time = 3.0
    timer.one_shot = true
    timer.timeout.connect(_on_timer_timeout)
    add_child(timer)


func _on_timer_timeout() -> void:
    get_tree().paused = false
    get_tree().reload_current_scene.call_deferred()


func _on_body_entered(_body: Node2D) -> void:
    print("You died :(")
    if audios:
        for audio in audios:
            audio_player.stream = audio
            audio_player.play()

    timer.start()
