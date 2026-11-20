extends Node


signal quitting

@export var random_seed: int = 12345


func _ready() -> void:
    seed(random_seed)


func _process(_delta: float) -> void:
    RenderingServer.global_shader_parameter_set("global_time_msec", Time.get_ticks_msec())


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui.pause"):
        quit_game()


func quit_game(exit_code := 0) -> void:
    push_warning("Exiting game, exit code %d" % exit_code)
    quitting.emit()
    get_tree().quit(exit_code)
