extends Node3D


@onready var sunlight := %BaseSkybox/Sunlight


func _ready() -> void:
    sunlight.rotation_degrees = Vector3(-45.0, 30.0, 0.0)

