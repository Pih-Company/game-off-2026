extends Control


@onready var energy_bar := %EnergyBar
@onready var energy_bar_fill: StyleBox = energy_bar.get_theme_stylebox("fill")

@export var full_color: Color = Color.BLUE
@export var danger_color: Color = Color.RED


func change_value(new_proportion: float) -> void:
    var proportion = new_proportion / energy_bar.max_value
    energy_bar.value = proportion
    energy_bar_fill.bg_color = proportion * full_color + (1.0 - proportion) * danger_color
