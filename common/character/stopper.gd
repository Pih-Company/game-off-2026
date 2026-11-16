class_name HoldStopper
extends HoldActionComponent

# Control variables
var can_stop := false

func _physics_process(delta: float) -> void:
    if not is_grabbing:
        # Recover energy while not holding
        if energy_timer.is_stopped() and energy_depleted_timer.is_stopped():
            update_energy(delta * energy_recovery)
    super._physics_process(delta)


func stop() -> void:
    if is_grabbing:
        return
    print("Stopper is stopping")
    is_grabbing = true
    can_move = false
    set_deferred("freeze", true)
    timer.start()
