class_name CameraRoom
extends Area2D

signal player_entered(room: CameraRoom, body: Node2D)


func _ready() -> void:
    add_to_group("camera_rooms")
    body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
    player_entered.emit(self, body)


func contains_body(body: Node2D) -> bool:
    return overlaps_body(body)


func get_rect() -> Rect2:
    var size: Vector2 = $CollisionShape2D.shape.size
    return Rect2(global_position - size / 2.0, size)
