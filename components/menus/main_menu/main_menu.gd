extends CanvasLayer

@onready var timer := $StartTimer

# Locations
@onready var debug_level := "uid://bdhd6a6e2670i"
@onready var map_selector := "uid://dwjiy8k5a1qnk"
@onready var map_baby_toss := "uid://cjkc4oxuh2u2w"


func _on_start_timer_timeout() -> void:
    print("Changing active scene")
    # get_tree().change_scene_to_file(debug_level)
    # get_tree().change_scene_to_file(map_selector)
    get_tree().change_scene_to_file(map_baby_toss)


func _ready() -> void:
    timer.timeout.connect(_on_start_timer_timeout)
    timer.start(1)
