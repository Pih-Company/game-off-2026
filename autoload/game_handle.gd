extends Node


signal quitting


func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui.pause"):
        quit_game()


func quit_game(exit_code := 0) -> void:
    push_warning("Exiting game, exit code %d" % exit_code)
    quitting.emit()
    get_tree().quit(exit_code)
