class_name HoldActionComponent
extends RigidBody2D


signal grabbed
signal released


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

# Physics variables
var empty_hold_physics_body: PhysicsBody2D
var hold_physics_body: PhysicsBody2D
var hold_joint: PinJoint2D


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

    empty_hold_physics_body = StaticBody2D.new()
    empty_hold_physics_body.name = "EmptyPhysicsBody"
    empty_hold_physics_body.collision_layer = 0
    empty_hold_physics_body.collision_mask = 0
    var empty_hold_physics_collider = CollisionShape2D.new()
    empty_hold_physics_collider.shape = CircleShape2D.new()
    empty_hold_physics_body.add_child(empty_hold_physics_collider)
    add_child(empty_hold_physics_body)

    hold_joint = PinJoint2D.new()
    add_child(hold_joint)
    # hold_joint.node_a = ".."  # Set to self
    # Node B gets set on grab


func update_energy(energy_delta: float) -> float:
    if energy_delta < 0:
        energy_timer.start()
    energy = clamp(energy + energy_delta, 0, max_energy)
    return energy


func energy_proportion() -> float:
    return energy / max_energy


func _physics_process(_delta: float) -> void:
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


func release() -> void:
    if not can_release():
        return
    print("ActionComponent is releasing")
    is_grabbing = false
    can_move = true

    # set_deferred("freeze", false)
    hold_joint.node_a = ""
    hold_joint.node_b = ""

    released.emit()


func grab() -> void:
    if is_grabbing:
        return
    print("Grabber is grabbing")
    is_grabbing = true
    can_move = false

    # set_deferred("freeze", true)
    hold_joint.node_a = ".."
    if hold_physics_body:
        hold_joint.node_b = hold_physics_body.get_path()
    else:
        hold_joint.node_b = empty_hold_physics_body.get_path()

    timer.start()
    grabbed.emit()
