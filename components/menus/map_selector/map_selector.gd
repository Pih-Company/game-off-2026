extends CanvasLayer


@onready var debug_btn: Array = [%DebugButton, "uid://bdhd6a6e2670i"]
@onready var visual_btn: Array = [%VisualButton, "uid://cq8pqt8x8c8vp"]
@onready var baby_toss_btn: Array = [%BabyTossButton, "res://components/levels/examples/baby_toss.tscn"]


func _on_button_pressed(scene_str: String) -> void:
    get_tree().change_scene_to_file(scene_str)


func _ready() -> void:
    for button in [debug_btn, visual_btn, baby_toss_btn]:
        button[0].pressed.connect(_on_button_pressed.bind(button[1]))
