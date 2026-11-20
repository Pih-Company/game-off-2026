class_name DebugPlayerInfo
extends CanvasLayer


@export var player: Player

@onready var is_grabbing: Label = %IsGrabbing/Value
@onready var is_grounded: Label = %IsGrounded/Value
@onready var num_holding: Label = %NumHolding/Value
@onready var num_grounded: Label = %NumGrounded/Value
@onready var l_hand: Label = %LHandEnergy/Value
@onready var r_hand: Label = %RHandEnergy/Value
@onready var l_foot: Label = %LFootEnergy/Value
@onready var r_foot: Label = %RFootEnergy/Value
@onready var god_mode: CheckButton = %GodModeToggle/Value


func _on_god_mode_toggled(toggled_on: bool) -> void:
    player.god_mode_enabled = toggled_on


func _ready() -> void:
    god_mode.toggled.connect(_on_god_mode_toggled)


func _process(_delta: float) -> void:
    is_grabbing.text = "%s" % player._is_grabbing
    is_grounded.text = "%s" % player._is_grounded
    num_holding.text = "%s" % player._num_holding
    num_grounded.text = "%s" % player._num_grounded
    l_hand.text = "%.1f / %.1f" % [player.l_hand.energy, player.l_hand.max_energy]
    r_hand.text = "%.1f / %.1f" % [player.r_hand.energy, player.r_hand.max_energy]
    l_foot.text = "%.1f / %.1f" % [player.l_foot.energy, player.l_foot.max_energy]
    r_foot.text = "%.1f / %.1f" % [player.r_foot.energy, player.r_foot.max_energy]
