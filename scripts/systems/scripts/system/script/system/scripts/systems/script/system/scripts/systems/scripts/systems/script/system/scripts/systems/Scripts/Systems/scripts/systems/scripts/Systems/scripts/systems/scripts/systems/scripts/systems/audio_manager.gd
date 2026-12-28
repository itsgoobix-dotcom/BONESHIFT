
extends Node
class_name BoneshiftAudioManager

@export var music_volume: float = 0.7
@export var sfx_volume: float = 0.8

var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready() -> void:
    music_player = AudioStreamPlayer.new()
    music_player.name = "MusicPlayer"
    add_child(music_player)

    sfx_player = AudioStreamPlayer.new()
    sfx_player.name = "SFXPlayer"
    add_child(sfx_player)

    update_volumes()

func play_music(stream: AudioStream) -> void:
    if stream == null:
        return

    music_player.stream = stream
    music_player.play()

func stop_music() -> void:
    music_player.stop()

func play_sound(stream: AudioStream) -> void:
    if stream == null:
        return

    sfx_player.stream = stream
    sfx_player.play()

func update_volumes() -> void:
    music_player.volume_db = linear_to_db(maxf(music_volume, 0.001))
    sfx_player.volume_db = linear_to_db(maxf(sfx_volume, 0.001))

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
    update_volumes()

func set_sfx_volume(value: float) -> void:
    sfx_volume = clampf(value, 0.0, 1.0)
    update_volumes()
