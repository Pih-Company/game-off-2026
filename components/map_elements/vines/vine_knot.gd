class_name VineKnot
extends Node2D

## A knot that a hand has to grab and hold for a while. When it comes loose, the linked
## VineRoot grows to its full length (it appears xd).

signal untangled

@export var vine: VineRoot
@export var untangled_segments: int = 30
@export var untangle_time := 1.5
@export var knot_radius := 22.0
@export var color := Color(0.42, 0.55, 0.22)

var progress := 0.0
var is_untangled := false

var _knot_body: StaticBody2D
var _knot_hold: GrabbableHold


func _ready() -> void:
    _knot_body = StaticBody2D.new()
    _knot_body.collision_layer = 0
    _knot_body.collision_mask = 0
    add_child(_knot_body)

    _knot_hold = GrabbableHold.new()
    _knot_hold.color = Color(color, 0.0)
    _knot_hold.physics_body = _knot_body
    for layer in [2, 3]:  # Arms and Legs
        _knot_hold.set_collision_mask_value(layer, true)
    var shape := CollisionShape2D.new()
    shape.shape = CircleShape2D.new()
    shape.shape.radius = knot_radius
    _knot_hold.add_child(shape)
    add_child(_knot_hold)


func _physics_process(delta: float) -> void:
    if is_untangled:
        return
    if _is_being_pulled():
        progress += delta
        if progress >= untangle_time:
            _untangle()
    queue_redraw()


func _is_being_pulled() -> bool:
    for body in _knot_hold.get_overlapping_bodies():
        if body is HoldGrabber and body.is_grabbing and body.hold_physics_body == _knot_body:
            return true
    return false


func _untangle() -> void:
    is_untangled = true
    for body in _knot_hold.get_overlapping_bodies():
        if body is HoldGrabber and body.is_grabbing and body.hold_physics_body == _knot_body:
            body.release()
        if body is HoldActionComponent:
            _knot_hold.on_body_exited(body)
    _knot_hold.queue_free()
    _knot_body.queue_free()
    if vine != null:
        vine.num_segments = untangled_segments
        vine.recreate_vine()
    untangled.emit()
    queue_redraw()


func _draw() -> void:
    if is_untangled:
        return
    # funny move while untangle
    var t := progress / untangle_time
    var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if progress > 0.0 and _is_being_pulled() else Vector2.ZERO
    var r := knot_radius * (1.0 - 0.5 * t)
    for i in 5:
        var angle := i * TAU / 5.0
        var center := shake + Vector2.from_angle(angle) * r * 0.4
        draw_arc(center, r * 0.6, angle, angle + TAU * 0.8, 16, color, 4.0)
