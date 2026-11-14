class_name HoldStopper
extends RigidBody2D


var timer: Timer
var can_move := true
var can_stop := false
var is_stopping := false


func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 0.5
    timer.one_shot = true
    add_child(timer)


func can_release() -> bool:
    return is_stopping and timer.is_stopped()


func stop() -> void:
    if is_stopping:
        return
    print("Stopper is stopping")
    can_move = false
    freeze = true
    is_stopping = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()


func release() -> void:
    if not can_release():
        return
    print("Stopper is releasing")
    is_stopping = false
    can_move = true
    set_deferred("freeze", false)
