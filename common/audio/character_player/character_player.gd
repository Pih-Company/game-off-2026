extends AudioStreamPlayer2D


@export var audio_base: String = "res://resources/audio/voices/debug"


var idle_audios: Array[AudioStream] = [
    # load("%s/debug_audio_1.wav" % audio_base),
]
var grab_audios: Array[AudioStream] = [
    # load("%s/debug_audio_2.wav" % audio_base),
]
var acc_audios: Array[AudioStream] = [
    # load("%s/debug_audio_3.wav" % audio_base),
    preload("res://resources/audio/effects/thud.mp3")
]
var debug_audios: Array[AudioStream] = [
    # load("%s/debug_audio_4.wav" % audio_base),
]


func _ready() -> void:
    var _arrays = [idle_audios, grab_audios, acc_audios, debug_audios]
    var _labels = ["Idle", "Grab", "Acceleration", "Debug"]
    for i in range(len(_arrays)):
        var arr = _arrays[i]
        var label = _labels[i]
        for k in range(len(arr)):
            arr[k].resource_name = "%s%d" % [label, k]


func _get_random_index(size: int) -> int:
    return randi() % size


func get_audio_from_arr(arr: Array[AudioStream]) -> AudioStream:
    if len(arr) == 0:
        return null
    return arr[_get_random_index(len(arr))]


func play_debug() -> void:
    stream = get_audio_from_arr(debug_audios)
    play()


func play_idle() -> void:
    stream = get_audio_from_arr(idle_audios)
    play()


func play_grab() -> void:
    stream = get_audio_from_arr(grab_audios)
    play()


func play_acc() -> void:
    stream = get_audio_from_arr(acc_audios)
    play()
