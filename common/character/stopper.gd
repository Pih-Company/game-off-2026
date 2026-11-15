class_name HoldStopper
extends RigidBody2D


const THRESHOLD: float = 1.0


var timer: Timer
var can_move := true
var can_stop := false
var is_stopping := false

# Energy variables
@export var max_energy: float = 1000.0
@export var energy_recovery: float = 10.0
var energy: float = max_energy
var hold_energy_cost: float = 0.0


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


func _physics_process(delta: float) -> void:
    # if is_stopping:
    #     # Use passive energy while holding
    #     update_energy(-delta * hold_energy_cost)
    # else:
    #     # Recover energy while not holding
    #     update_energy(delta * energy_recovery)

    if energy <= THRESHOLD:
        release()


func can_release() -> bool:
    return is_stopping and timer.is_stopped()


func stop() -> void:
    if is_stopping:
        return
    print("Stopper is stopping")
    is_stopping = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()


func release() -> void:
    if not can_release():
        return
    print("Stopper is releasing")
    is_stopping = false
    can_move = true
    set_deferred("freeze", false)
