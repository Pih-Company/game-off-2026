class_name FallZone
extends Area2D

## If fall, restart.


func _ready() -> void:
    collision_layer = 0
    collision_mask = 8  # Torso/Head layer
    monitorable = false
    body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
    get_tree().paused = false
    get_tree().reload_current_scene.call_deferred()
