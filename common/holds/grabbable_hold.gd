class_name GrabbableHold
extends Area2D

@export var color: Color = Color.BLUE
@export var energy_cost: float = 1.0


func on_body_entered(body: RigidBody2D) -> void:
    if body is HoldGrabber:
        body.can_grab = true
    if body is HoldStopper:
        body.can_stop = true


func on_body_exited(body: RigidBody2D) -> void:
    if body is HoldGrabber:
        body.can_grab = false
    if body is HoldStopper:
        body.can_stop = false


func _ready() -> void:
    body_entered.connect(on_body_entered)
    body_exited.connect(on_body_exited)


func _draw() -> void:
    var inv := global_transform.affine_inverse()
    for child in self.get_children():
        if not (child is CollisionShape2D and child.shape):
            continue
        draw_set_transform_matrix(inv * child.global_transform)
        child.shape.draw(get_canvas_item(), color)
    draw_set_transform_matrix(Transform2D.IDENTITY)
