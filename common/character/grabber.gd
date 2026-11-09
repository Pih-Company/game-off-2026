class_name HoldGrabber
extends RigidBody2D


var timer: Timer
var can_move := true
var can_grab := false
var is_grabbing := false


func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 0.5
    timer.one_shot = true
    add_child(timer)


func can_release() -> bool:
    return is_grabbing and timer.is_stopped()


func grab() -> void:
    if is_grabbing:
        return
    print("Grabber is grabbing")
    is_grabbing = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()


func release() -> void:
    if not can_release():
        return
    print("Grabber is releasing")
    is_grabbing = false
    can_move = true
    set_deferred("freeze", false)

