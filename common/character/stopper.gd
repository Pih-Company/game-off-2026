class_name HoldStopper
extends RigidBody2D


const THRESHOLD: float = 1.0


var timer: Timer
var can_move := true
var can_stop := false
var is_grabbing := false

# Energy variables
@export var max_energy: float = 1000.0
@export var energy_recovery: float = 10.0
@onready var energy: float = max_energy
var hold_energy_cost: float = 0.0
var hold_energy_multiplier: float = 1.0


func _ready() -> void:
    timer = Timer.new()
    timer.wait_time = 0.5
    timer.one_shot = true
    add_child(timer)


func update_energy(energy_delta: float) -> float:
    energy = clamp(energy + energy_delta, 0, max_energy)
    return energy


func energy_proportion() -> float:
    return energy / max_energy


func _physics_process(_delta: float) -> void:
    if energy <= THRESHOLD:
        release()


func can_release() -> bool:
    return is_grabbing and timer.is_stopped()


func stop() -> void:
    if is_grabbing:
        return
    print("Stopper is stopping")
    is_grabbing = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()


func release() -> void:
    if not can_release():
        return
    print("Stopper is releasing")
    is_grabbing = false
    can_move = true
    set_deferred("freeze", false)
