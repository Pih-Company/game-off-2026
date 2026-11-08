extends CanvasLayer

@onready var timer := $StartTimer

# Locations
@onready var debug_level := "uid://bdhd6a6e2670i"


func _on_start_timer_timeout() -> void:
    print("Changing active scene")
    get_tree().change_scene_to_file(debug_level)


func _ready() -> void:
    timer.timeout.connect(_on_start_timer_timeout)
    timer.start(2)
