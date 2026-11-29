class_name GrabbableHold
extends Area2D

@export var color: Color = Color.BLUE
@export var energy_cost: float = 10.0

@export var players_ban: Array[String] = []

# Physics
@export var physics_body: PhysicsBody2D


func on_body_entered(body: RigidBody2D) -> void:
    if body is HoldActionComponent:
        if body.player_id in players_ban:
            return
        body.touching_hold_nodes += 1
        body.node_hold_energy_cost = energy_cost
    if body is HoldGrabber:
        body.hold_physics_body = physics_body


func on_body_exited(body: RigidBody2D) -> void:
    if not body is HoldActionComponent:
        return
    if body.player_id in players_ban:
        return
    body.touching_hold_nodes = max(body.touching_hold_nodes - 1, 0)
    # Only forget the hold once the limb left every hold node (e.g. all vine segments)
    if body.touching_hold_nodes > 0:
        return
    body.node_hold_energy_cost = 0.0
    if body is HoldGrabber:
        body.hold_physics_body = null


func _ready() -> void:
    body_entered.connect(on_body_entered)
    body_exited.connect(on_body_exited)


# func _draw() -> void:
#     var inv := global_transform.affine_inverse()
#     for child in self.get_children():
#         if not (child is CollisionShape2D and child.shape):
#             continue
#         draw_set_transform_matrix(inv * child.global_transform)
#         child.shape.draw(get_canvas_item(), color)
#     draw_set_transform_matrix(Transform2D.IDENTITY)
