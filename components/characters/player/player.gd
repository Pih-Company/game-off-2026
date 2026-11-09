extends Node2D

@export var l_hand_strength := 10.0
@export var l_foot_strength := 10.0
@export var r_hand_strength := 5.0
@export var r_foot_strength := 5.0
@export var max_impulse := 2000.0

# @onready var head: RigidBody2D = %Head
# @onready var torso: RigidBody2D = %Torso
# @onready var l_upper_arm: RigidBody2D = %LUpperArm
# @onready var l_lower_arm: RigidBody2D = %LLowerArm
@onready var l_hand: RigidBody2D = %LHand
# @onready var l_upper_leg: RigidBody2D = %LUpperLeg
# @onready var l_lower_leg: RigidBody2D = %LLowerLeg
@onready var l_foot: RigidBody2D = %LFoot
# @onready var r_upper_arm: RigidBody2D = %RUpperArm
# @onready var r_lower_arm: RigidBody2D = %RLowerArm
@onready var r_hand: RigidBody2D = %RHand
# @onready var r_upper_leg: RigidBody2D = %RUpperLeg
# @onready var r_lower_leg: RigidBody2D = %RLowerLeg
@onready var r_foot: RigidBody2D = %RFoot

@onready var l_wrist: PinJoint2D = %LWrist
@onready var l_ankle: PinJoint2D = %LAnkle
@onready var r_wrist: PinJoint2D = %RWrist
@onready var r_ankle: PinJoint2D = %RAnkle


var _drag := Vector2.ZERO


func _input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        _drag += event.relative



func _physics_process(_delta: float) -> void:
    var d := _drag
    _drag = Vector2.ZERO
    if Input.is_action_pressed("player.hand_left"):
        l_hand.apply_central_impulse((l_hand_strength * d).limit_length(max_impulse))

    if Input.is_action_pressed("player.hand_right"):
        r_hand.apply_central_impulse((r_hand_strength * d).limit_length(max_impulse))

    if Input.is_action_pressed("player.foot_left"):
        l_foot.apply_central_impulse((l_foot_strength * d).limit_length(max_impulse))

    if Input.is_action_pressed("player.foot_right"):
        r_foot.apply_central_impulse((r_foot_strength * d).limit_length(max_impulse))
