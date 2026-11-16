class_name HoldGrabber
extends HoldActionComponent


# Control variables
var can_grab := false


func _physics_process(delta: float) -> void:
    if is_grabbing:
        # Use passive energy while holding
        update_energy(-delta * hold_energy_multiplier * hold_energy_cost)
    else:
        # Recover energy while not holding
        if energy_timer.is_stopped() and energy_depleted_timer.is_stopped():
            update_energy(delta * energy_recovery)

    super._physics_process(delta)


func grab() -> void:
    if is_grabbing:
        return
    print("Grabber is grabbing")
    is_grabbing = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()
