extends Node2D

# Movement
@export var l_hand_strength := 5.0
@export var l_foot_strength := 5.0
@export var r_hand_strength := 5.0
@export var r_foot_strength := 5.0
@export var l_hand_counterstrength := 10.0
@export var l_foot_counterstrength := 10.0
@export var r_hand_counterstrength := 10.0
@export var r_foot_counterstrength := 10.0
@export var pid_gain_p := 1.0
@export var pid_gain_d := 10.0
@export var max_impulse := 100.0

# Energy
@export var max_energy := 1000.0

# Drawing
@export var textures: Dictionary[StringName, Texture2D] = {
    "Head": load("uid://ubwju5utahe4"),  # Otto
}
@export var color := Color.BLACK

@onready var limbs := $Limbs
@onready var joints := $Joints

@onready var head: RigidBody2D = %Head
@onready var torso: RigidBody2D = %Torso
@onready var l_upper_arm: RigidBody2D = %LUpperArm
@onready var l_lower_arm: RigidBody2D = %LLowerArm
@onready var l_hand: HoldGrabber = %LHand
@onready var l_upper_leg: RigidBody2D = %LUpperLeg
@onready var l_lower_leg: RigidBody2D = %LLowerLeg
@onready var l_foot: RigidBody2D = %LFoot
@onready var r_upper_arm: RigidBody2D = %RUpperArm
@onready var r_lower_arm: RigidBody2D = %RLowerArm
@onready var r_hand: HoldGrabber = %RHand
@onready var r_upper_leg: RigidBody2D = %RUpperLeg
@onready var r_lower_leg: RigidBody2D = %RLowerLeg
@onready var r_foot: RigidBody2D = %RFoot

@onready var neck: PinJoint2D = %Neck
@onready var l_shoulder: PinJoint2D = %LShoulder
@onready var l_elbow: PinJoint2D = %LElbow
@onready var l_wrist: PinJoint2D = %LWrist
@onready var l_hip: PinJoint2D = %LHip
@onready var l_knee: PinJoint2D = %LKnee
@onready var l_ankle: PinJoint2D = %LAnkle
@onready var r_shoulder: PinJoint2D = %RShoulder
@onready var r_elbow: PinJoint2D = %RElbow
@onready var r_wrist: PinJoint2D = %RWrist
@onready var r_hip: PinJoint2D = %RHip
@onready var r_knee: PinJoint2D = %RKnee
@onready var r_ankle: PinJoint2D = %RAnkle


var l_hand_energy := max_energy
var r_hand_energy := max_energy
var l_foot_energy := max_energy
var r_foot_energy := max_energy

# var _drag := Vector2.ZERO
var _mouse_target := Vector2.ZERO
var _prev_error := Vector2.ZERO


func _process(_delta: float) -> void:
    queue_redraw()
    _mouse_target = get_global_mouse_position()


func _physics_process(_delta: float) -> void:
    var limb: RigidBody2D = null
    var strength: float
    var counterstrength: float

    if Input.is_action_pressed("player.hand_left"):
        limb = l_hand
        strength = l_hand_strength
        counterstrength = l_hand_counterstrength

    if Input.is_action_pressed("player.hand_right"):
        limb = r_hand
        strength = r_hand_strength
        counterstrength = r_hand_counterstrength

    if Input.is_action_pressed("player.foot_left"):
        limb = l_foot
        strength = l_foot_strength
        counterstrength = l_foot_counterstrength

    if Input.is_action_pressed("player.foot_right"):
        limb = r_foot
        strength = r_foot_strength
        counterstrength = r_foot_counterstrength

    if limb:
        if Input.is_action_pressed("player.action"):
            if limb is HoldGrabber and limb.can_grab:
                limb.grab()

            if limb is HoldStopper and limb.can_stop:
                limb.stop()
        else:
            var error = _mouse_target - limb.global_position
            var error_d = error - _prev_error
            _prev_error = error

            if limb.can_move:
                limb.apply_central_impulse(strength * (pid_gain_p * error + pid_gain_d * error_d).limit_length(max_impulse))
            else:
                if limb.can_release() and not Input.is_action_pressed("player.block_hold"):
                    limb.release()
                else:
                    var counter_limb: RigidBody2D
                    if limb.name == "LHand":
                        counter_limb = l_lower_arm
                    elif limb.name == "LFoot":
                        counter_limb = l_lower_leg
                    elif limb.name == "RHand":
                        counter_limb = r_lower_arm
                    elif limb.name == "RFoot":
                        counter_limb = r_lower_leg
                    counter_limb.apply_central_impulse(-1 * counterstrength * (pid_gain_p * error + pid_gain_d * error_d).limit_length(max_impulse))


func _draw_textured_circle(r: float, tex: Texture2D, segments := 32) -> void:
    var pts := PackedVector2Array()
    var uvs := PackedVector2Array()
    for i in segments:
        var u := Vector2.from_angle(TAU * i / segments)
        pts.append(u * r)
        uvs.append(u * 0.5 + Vector2(0.5, 0.5))
    draw_colored_polygon(pts, Color.WHITE, uvs, tex)


func _draw_corrugated_circle(proportion: float, r: float, poly_color: Color, segments := 160) -> void:
    var pts := PackedVector2Array()
    for i in segments:
        var u := Vector2.from_angle(TAU * i / segments)
        pts.append(u * r * (1 + proportion * sin(10 * TAU * i / segments)))
    draw_colored_polygon(pts, poly_color)


func _draw() -> void:
    var inv := global_transform.affine_inverse()
    for limb in limbs.get_children():
        var tex: Texture2D = textures.get(limb.name)
        for child in limb.get_children():
            if not (child is CollisionShape2D and child.shape):
                continue
            draw_set_transform_matrix(inv * child.global_transform)
            if limb.name in ["LHand", "RHand"]:
                pass
            elif tex:
                _draw_textured_circle(child.shape.radius, tex)
            else:
                child.shape.draw(get_canvas_item(), color)
    draw_set_transform_matrix(Transform2D.IDENTITY)
