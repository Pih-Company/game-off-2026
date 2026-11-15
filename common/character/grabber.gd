class_name HoldGrabber
extends RigidBody2D


const THRESHOLD: float = 1.0


# Control variables
var timer: Timer
var can_move := true
var can_grab := false
var is_grabbing := false

# Energy variables
@export var max_energy: float = 100.0
@export var energy_recovery: float = 50.0
@export var energy_timer_time: float = 0.5
@export var energy_depleted_timer_time: float = 2.0
var energy_timer: Timer
var energy_depleted_timer: Timer
@onready var energy: float = max_energy
var hold_energy_cost: float = 0.0
var hold_energy_multiplier: float = 1.0


func _on_energy_depleted_timer_timeout() -> void:
    can_move = true


func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 0.5
    timer.one_shot = true
    add_child(timer)

    energy_timer = Timer.new()
    energy_timer.wait_time = energy_timer_time
    energy_timer.one_shot = true
    add_child(energy_timer)

    energy_depleted_timer = Timer.new()
    energy_depleted_timer.wait_time = energy_depleted_timer_time
    energy_depleted_timer.one_shot = true
    energy_depleted_timer.timeout.connect(_on_energy_depleted_timer_timeout)
    add_child(energy_depleted_timer)


func update_energy(energy_delta: float) -> float:
    if energy_delta < 0:
        energy_timer.start()
    energy = clamp(energy + energy_delta, 0, max_energy)
    return energy


func energy_proportion() -> float:
    return energy / max_energy


func _physics_process(delta: float) -> void:
    if is_grabbing:
        # Use passive energy while holding
        update_energy(-delta * hold_energy_multiplier * hold_energy_cost)
    else:
        # Recover energy while not holding
        if energy_timer.is_stopped() and energy_depleted_timer.is_stopped():
            update_energy(delta * energy_recovery)

    if energy <= THRESHOLD:
        release()
        if energy_depleted_timer.is_stopped():
            energy_depleted_timer.start()
            can_move = false
        else:
            # Get it over the thresholds otherwise the timer starts back inmediately
            update_energy(THRESHOLD)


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

