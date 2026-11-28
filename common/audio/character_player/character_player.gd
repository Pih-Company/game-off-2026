extends AudioStreamPlayer2D


var idle_audios: Array[AudioStream] = [
    preload("res://resources/debug/debug_audio_1.wav"),
    preload("res://resources/debug/debug_audio_2.wav"),
]
var grab_audios: Array[AudioStream] = [
    preload("res://resources/debug/debug_audio_3.wav"),
]
var acc_audios: Array[AudioStream] = [
    preload("res://resources/debug/debug_audio_4.wav"),
]

var debug_audios: Array[AudioStream] = [
    preload("res://resources/debug/debug_audio_1.wav"),
    preload("res://resources/debug/debug_audio_2.wav"),
    preload("res://resources/debug/debug_audio_3.wav"),
    preload("res://resources/debug/debug_audio_4.wav"),
]


func _get_random_index(size: int) -> int:
    return randi() % size


func get_audio_from_arr(arr: Array[AudioStream]) -> AudioStream:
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

