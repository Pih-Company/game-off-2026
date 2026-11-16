class_name Player
extends Node2D

# Movement
@export var l_hand_strength := 4.0
@export var l_foot_strength := 4.0
@export var r_hand_strength := 4.0
@export var r_foot_strength := 4.0
@export var l_hand_counterstrength := 5.0
@export var l_foot_counterstrength := 5.0
@export var r_hand_counterstrength := 5.0
@export var r_foot_counterstrength := 5.0
@export var pid_gain_p := 1.0
@export var pid_gain_d := 10.0
@export var max_impulse := 100.0

@export var movement_efficiency := 0.1
@export var movement_energy_expenditure_multiplier := 1.0

# UI elements
@export var energy_bar_offset: Vector2 = Vector2(30, 20)
@onready var l_hand_bar: Control = $LHandEnergyBar
@onready var r_hand_bar: Control = $RHandEnergyBar
@onready var l_foot_bar: Control = $LFootEnergyBar
@onready var r_foot_bar: Control = $RFootEnergyBar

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

@onready var l_hand_ground_detector: Area2D = %LHand/GroundDetector
@onready var r_hand_ground_detector: Area2D = %RHand/GroundDetector
@onready var l_foot_ground_detector: Area2D = %LFoot/GroundDetector
@onready var r_foot_ground_detector: Area2D = %RFoot/GroundDetector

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

# var _drag := Vector2.ZERO
var _is_grounded := false
var _is_grabbing := false
var _num_holding := 0
var _num_grounded := 0
var _mouse_target := Vector2.ZERO
var _prev_error := {
    "LHand": Vector2.ZERO,
    "RHand": Vector2.ZERO,
    "LFoot": Vector2.ZERO,
    "RFoot": Vector2.ZERO,
}


func _on_ground_detector_enter(_body: Node2D) -> void:
    # _is_grounded = true
    _num_grounded += 1


func _on_ground_detector_exit(_body: Node2D) -> void:
    _num_grounded -= 1


func _ready() -> void:
    l_hand_ground_detector.body_entered.connect(_on_ground_detector_enter)
    r_hand_ground_detector.body_entered.connect(_on_ground_detector_enter)
    l_foot_ground_detector.body_entered.connect(_on_ground_detector_enter)
    r_foot_ground_detector.body_entered.connect(_on_ground_detector_enter)
    l_hand_ground_detector.body_exited.connect(_on_ground_detector_exit)
    r_hand_ground_detector.body_exited.connect(_on_ground_detector_exit)
    l_foot_ground_detector.body_exited.connect(_on_ground_detector_exit)
    r_foot_ground_detector.body_exited.connect(_on_ground_detector_exit)


func _process(_delta: float) -> void:
    _mouse_target = get_global_mouse_position()

    l_hand_bar.position = l_hand.position - energy_bar_offset
    r_hand_bar.position = r_hand.position + energy_bar_offset
    l_foot_bar.position = l_foot.position - energy_bar_offset
    r_foot_bar.position = r_foot.position + energy_bar_offset

    l_hand_bar.change_value(l_hand.energy_proportion())
    r_hand_bar.change_value(r_hand.energy_proportion())
    l_foot_bar.change_value(l_foot.energy_proportion())
    r_foot_bar.change_value(r_foot.energy_proportion())

    # _is_grabbing = [l_hand, r_hand, l_foot, r_foot].any(func (x): return x.is_grabbing)
    _is_grabbing = _num_holding > 0
    _is_grounded = _num_grounded > 0


func _physics_process(delta: float) -> void:
    var arr_limbs: Array[RigidBody2D] = []
    var arr_strengths: Array[float] = []
    var arr_counterstrengths: Array[float] = []


    if Input.is_action_pressed("player.hand_left"):
        arr_limbs.append(l_hand)
        arr_strengths.append(l_hand_strength)
        arr_counterstrengths.append(l_hand_counterstrength)

    if Input.is_action_pressed("player.hand_right"):
        arr_limbs.append(r_hand)
        arr_strengths.append(r_hand_strength)
        arr_counterstrengths.append(r_hand_counterstrength)

    if Input.is_action_pressed("player.foot_left"):
        arr_limbs.append(l_foot)
        arr_strengths.append(l_foot_strength)
        arr_counterstrengths.append(l_foot_counterstrength)

    if Input.is_action_pressed("player.foot_right"):
        arr_limbs.append(r_foot)
        arr_strengths.append(r_foot_strength)
        arr_counterstrengths.append(r_foot_counterstrength)

    # var _strength_divider = 5.0
    # if _is_grounded or [l_hand, r_hand, l_foot, r_foot].any(func (x): return x.is_grabbing):
    #     print("Player is grounded or grabbing!")
    #     _strength_divider = 1.0

    var _strength_divider = 4.0
    if _is_grounded:
        _strength_divider = 1.0
    elif _is_grabbing:
        _strength_divider = 2.0

    for i in range(len(arr_limbs)):
        var limb = arr_limbs[i]
        var strength = arr_strengths[i] / _strength_divider
        var counterstrength = arr_counterstrengths[i] / _strength_divider

        if Input.is_action_just_pressed("player.action"):
            if limb is HoldGrabber and limb.can_grab:
                if not limb.is_grabbing:
                    _num_holding += 1
                limb.grab()

            if limb is HoldStopper and limb.can_stop:
                if not limb.is_grabbing:
                    _num_holding += 1
                limb.stop()
        else:
            var error = _mouse_target - limb.global_position
            var error_d = error - _prev_error[limb.name]
            _prev_error[limb.name] = error

            var base_impulse = (pid_gain_p * error + pid_gain_d * error_d).limit_length(max_impulse)
            limb.update_energy(-(1.0 - movement_efficiency) * movement_energy_expenditure_multiplier * delta * base_impulse.length())

            if limb.can_move:
                limb.apply_central_impulse(strength * base_impulse)

            if limb.is_grabbing:
                if limb.can_release() and not Input.is_action_pressed("player.block_hold"):
                    limb.release()
                    _num_holding -= 1
                else:
                    var counter_limb: RigidBody2D
                    if limb.name == "LHand":
                        counter_limb = l_upper_arm
                    elif limb.name == "LFoot":
                        counter_limb = l_upper_leg
                    elif limb.name == "RHand":
                        counter_limb = r_upper_arm
                    elif limb.name == "RFoot":
                        counter_limb = r_upper_leg
                    counter_limb.apply_central_impulse(counterstrength * base_impulse)

    # var hold_energy_multiplier_den: int = 0
    # for limb in [l_hand, r_hand, l_foot, r_foot]:
    #     hold_energy_multiplier_den += int(limb.is_grabbing)
    # var hold_energy_multiplier = 1.0 / hold_energy_multiplier_den
    var hold_energy_multiplier = 1.0 / clamp(_num_holding, 1, 4)
    for limb in [l_hand, r_hand, l_foot, r_foot]:
        limb.hold_energy_multiplier = hold_energy_multiplier
