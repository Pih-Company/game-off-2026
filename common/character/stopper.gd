class_name HoldStopper
extends RigidBody2D


var can_move := true
var can_stop := false
var is_stopping := false


func stop() -> void:
    print("Stopper is stopping")
    can_move = false
    freeze = true


func release() -> void:
    print("Stopper is releasing")
    can_move = true
    freeze = false

