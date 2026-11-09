class_name GrabbableHold
extends Area2D

@export var energy_cost: float = 1.0


func on_body_entered(body: RigidBody2D) -> void:
    if body is HoldGrabber:
        body.can_grab = true


func on_body_exited(body: RigidBody2D) -> void:
    if body is HoldGrabber:
        body.can_grab = false


func _ready() -> void:
    body_entered.connect(on_body_entered)
    body_exited.connect(on_body_exited)
