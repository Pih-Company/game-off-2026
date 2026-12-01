class_name Player
extends Node2D

# Control
@export var player_id: String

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

# Throwing
@export var can_throw := false
@export var throw_strength := 3.0

@export var movement_efficiency := 0.1
@export var movement_energy_expenditure_multiplier := 1.0

# Sound playing
@export var min_idle_sound_period: float = 1.0
# @export var max_idle_sound_period: float = 60.0
@export var idle_sound_prob_per_second: float = 0.1
@export var torso_acc_audio_threshold: float = 3000.0
const ACCEL_SMOOTHING := 0.2
const ACCEL_HYSTERESIS := 0.7
var accel_triggered := false

# Cheats
@export var cheat_god_mode: bool = false
@export var cheat_force_grounded: bool = false
@export var cheat_force_grabbing: bool = false
@export var disable_inputs: bool = false

# UI elements
@export var energy_bar_offset: Vector2 = Vector2(30, 20)
@onready var l_hand_bar: Control = $LHandEnergyBar
@onready var r_hand_bar: Control = $RHandEnergyBar
@onready var l_foot_bar: Control = $LFootEnergyBar
@onready var r_foot_bar: Control = $RFootEnergyBar

@onready var limbs := $Limbs
@onready var joints := $Joints

@onready var camera := %Camera
@onready var audio_player := %CharacterPlayer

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

# Sound
var delta_last_idle_played := 0.0
# var torso_speed_rate_of_change: float
var torso_speed_rate_of_change: Vector2
var accel_vec_smoothed: Vector2 = Vector2.ZERO
var accel_smoothed: float = 0.0
@onready var torso_prev_velocity: Vector2 = torso.linear_velocity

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
    _num_grounded += 1


func _on_ground_detector_exit(_body: Node2D) -> void:
    _num_grounded -= 1


func _on_grabbed() -> void:
    _num_holding += 1
    audio_player.play_grab()


func _on_released() -> void:
    _num_holding -= 1


func _ready() -> void:
    for child in limbs.get_children():
        if child is HoldActionComponent:
            child.player_id = player_id

    for detector in [l_foot_ground_detector, r_foot_ground_detector]:
        detector.body_entered.connect(_on_ground_detector_enter)
        detector.body_exited.connect(_on_ground_detector_exit)

    for limb in [l_hand, r_hand, l_foot, r_foot]:
        limb.grabbed.connect(_on_grabbed)
        limb.released.connect(_on_released)

    _check_camera()


func _input(event: InputEvent) -> void:
    if disable_inputs:
        return
    if event.is_action_pressed("debug.play_debug_audio"):
        audio_player.play_debug()


func _process(delta: float) -> void:
    _mouse_target = get_global_mouse_position()

    l_hand_bar.position = l_hand.position - energy_bar_offset
    r_hand_bar.position = r_hand.position + energy_bar_offset
    l_foot_bar.position = l_foot.position - energy_bar_offset
    r_foot_bar.position = r_foot.position + energy_bar_offset

    l_hand_bar.change_value(l_hand.energy_proportion())
    r_hand_bar.change_value(r_hand.energy_proportion())
    l_foot_bar.change_value(l_foot.energy_proportion())
    r_foot_bar.change_value(r_foot.energy_proportion())

    _is_grabbing = (_num_holding > 0) or cheat_force_grabbing
    _is_grounded = (_num_grounded > 0) or cheat_force_grounded

    # Audio management
    if not audio_player.playing and delta_last_idle_played >= min_idle_sound_period and (randf() < 1 - exp(-idle_sound_prob_per_second * delta)):
        audio_player.play_idle()
        delta_last_idle_played = 0.0
    else:
        delta_last_idle_played += delta


func _check_camera() -> void:
    var has_room_camera := get_tree().get_first_node_in_group("room_camera") != null
    camera.enabled = not disable_inputs and not has_room_camera


func _physics_process(delta: float) -> void:
    if cheat_god_mode:
        for limb in [l_hand, r_hand, l_foot, r_foot]:
            limb.update_energy(limb.max_energy)

    var arr_limbs: Array[RigidBody2D] = []
    var arr_strengths: Array[float] = []
    var arr_counterstrengths: Array[float] = []

    if Input.is_action_pressed("player.hand_left") and not disable_inputs:
        arr_limbs.append(l_hand)
        arr_strengths.append(l_hand_strength)
        arr_counterstrengths.append(l_hand_counterstrength)

    if Input.is_action_pressed("player.hand_right") and not disable_inputs:
        arr_limbs.append(r_hand)
        arr_strengths.append(r_hand_strength)
        arr_counterstrengths.append(r_hand_counterstrength)

    if Input.is_action_pressed("player.foot_left") and not disable_inputs:
        arr_limbs.append(l_foot)
        arr_strengths.append(l_foot_strength)
        arr_counterstrengths.append(l_foot_counterstrength)

    if Input.is_action_pressed("player.foot_right") and not disable_inputs:
        arr_limbs.append(r_foot)
        arr_strengths.append(r_foot_strength)
        arr_counterstrengths.append(r_foot_counterstrength)

    var _strength_divider = 4.0
    if _is_grounded:
        _strength_divider = 1.0
    # elif _is_grabbing:
    #     _strength_divider = 2.0

    for i in range(len(arr_limbs)):
        var limb = arr_limbs[i]
        var strength = arr_strengths[i] / _strength_divider
        var counterstrength = arr_counterstrengths[i] / _strength_divider

        if Input.is_action_just_pressed("player.action"):
            if limb is HoldActionComponent and limb.can_grab:
                limb.grab()
        else:
            var error = _mouse_target - limb.global_position
            var error_d = error - _prev_error[limb.name]
            _prev_error[limb.name] = error

            var base_impulse = (pid_gain_p * error + pid_gain_d * error_d).limit_length(max_impulse)
            limb.update_energy(-(1.0 - movement_efficiency) * movement_energy_expenditure_multiplier * delta * base_impulse.length())

            if limb.can_move:
                limb.apply_central_impulse(strength * base_impulse)
                # if not _is_grabbing:
                #     torso.apply_central_impulse(-strength * base_impulse)
                # if _is_grounded:
                #     torso.apply_central_impulse(-strength * base_impulse)

            if limb.is_grabbing:
                if limb.can_release() and not Input.is_action_pressed("player.block_hold"):
                    limb.release()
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
                    if limb.hold_physics_body and limb.hold_physics_body is RigidBody2D and can_throw:
                        limb.hold_physics_body.apply_central_impulse(throw_strength * base_impulse)
                    # if _is_grounded:
                    #     torso.apply_central_impulse(-counterstrength * base_impulse)

    var hold_energy_multiplier = 1.0 / clamp(_num_holding, 1, 4)
    for limb in [l_hand, r_hand, l_foot, r_foot]:
        limb.hold_energy_multiplier = hold_energy_multiplier

    # Audio management
    # torso_speed_rate_of_change = (torso.linear_velocity.length() - torso_prev_velocity.length()) / delta
    if delta <= 0.0:
        # torso_speed_rate_of_change = 0.0
        torso_speed_rate_of_change = Vector2.ZERO
    else:
        torso_speed_rate_of_change = ((torso.linear_velocity - torso_prev_velocity) / delta)
    accel_vec_smoothed += (1.0 - exp(-delta / ACCEL_SMOOTHING)) * (torso_speed_rate_of_change - accel_vec_smoothed)
    accel_smoothed = accel_vec_smoothed.length()

    # if not audio_player.playing and torso_speed_rate_of_change >= torso_acc_audio_threshold:
    if not accel_triggered and accel_smoothed >= torso_acc_audio_threshold:
        accel_triggered = true
        if not audio_player.playing:
            audio_player.play_acc()
    elif accel_triggered and accel_smoothed < torso_acc_audio_threshold * ACCEL_HYSTERESIS:
        accel_triggered = false

    torso_prev_velocity = torso.linear_velocity
