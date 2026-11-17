class_name HoldGrabber
extends HoldActionComponent


func _physics_process(delta: float) -> void:
    if is_grabbing:
        # Use passive energy while holding
        update_energy(-delta * hold_energy_multiplier * hold_energy_cost)
    else:
        # Recover energy while not holding
        if energy_timer.is_stopped() and energy_depleted_timer.is_stopped():
            update_energy(delta * energy_recovery)

    super._physics_process(delta)
