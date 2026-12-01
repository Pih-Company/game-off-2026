class_name RoomCamera
extends Camera2D

## stays inside the current CameraRoom, and when the followed body
## leaves it, pauses the game and slides to the next room.

@export var transition_time := 0.6

var target: Node2D
var current_room: CameraRoom
var _transitioning := false


func _enter_tree() -> void:
    add_to_group("room_camera")


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    make_current()


func set_target(body: Node2D) -> void:
    target = body
    var room := _find_room_at(target.global_position)
    if current_room == null:
        current_room = room
        global_position = _clamped_center(target.global_position, current_room)
    elif room != null and room != current_room:
        _transition_to(room)


func _process(_delta: float) -> void:
    if target == null or _transitioning:
        return
    if current_room == null or not current_room.get_rect().has_point(target.global_position):
        var room := _find_room_at(target.global_position)
        if room != null and current_room == null:
            current_room = room
        elif room != null and room != current_room:
            _transition_to(room)
            return
    global_position = _clamped_center(target.global_position, current_room)


func _find_room_at(point: Vector2) -> CameraRoom:
    for room: CameraRoom in get_tree().get_nodes_in_group("camera_rooms"):
        if room.get_rect().has_point(point):
            return room
    return null


func _clamped_center(point: Vector2, room: CameraRoom) -> Vector2:
    if room == null:
        return point
    var rect := room.get_rect()
    var half_view := get_viewport_rect().size / zoom / 2.0
    var center := point
    for axis in 2:
        if rect.size[axis] <= half_view[axis] * 2.0:
            center[axis] = rect.get_center()[axis]
        else:
            center[axis] = clampf(point[axis], rect.position[axis] + half_view[axis], rect.end[axis] - half_view[axis])
    return center


func _transition_to(room: CameraRoom) -> void:
    _transitioning = true
    current_room = room
    get_tree().paused = true
    var tween := create_tween()
    tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(self, "global_position", _clamped_center(target.global_position, room), transition_time)
    await tween.finished
    get_tree().paused = false
    _transitioning = false
