
extends Node
class_name BoneshiftGameManager

signal game_started
signal game_paused
signal game_resumed
signal game_over
signal game_restarted
signal survival_time_changed(seconds: float)

enum GameState {
    MENU,
    PLAYING,
    PAUSED,
    GAME_OVER
}

var current_state: GameState = GameState.MENU
var survival_time: float = 0.0
var current_wave: int = 0

func _process(delta: float) -> void:
    if current_state != GameState.PLAYING:
        return

    survival_time += delta
    survival_time_changed.emit(survival_time)

func start_game() -> void:
    current_state = GameState.PLAYING
    survival_time = 0.0
    current_wave = 1

    get_tree().paused = false
    game_started.emit()

func pause_game() -> void:
    if current_state != GameState.PLAYING:
        return

    current_state = GameState.PAUSED
    get_tree().paused = true
    game_paused.emit()

func resume_game() -> void:
    if current_state != GameState.PAUSED:
        return

    current_state = GameState.PLAYING
    get_tree().paused = false
    game_resumed.emit()

func end_game() -> void:
    if current_state == GameState.GAME_OVER:
        return

    current_state = GameState.GAME_OVER
    get_tree().paused = false
    game_over.emit()

func restart_game() -> void:
    get_tree().paused = false
    survival_time = 0.0
    current_wave = 0

    game_restarted.emit()
    get_tree().reload_current_scene()

func set_current_wave(wave: int) -> void:
    current_wave = maxi(wave, 1)

func get_survival_time() -> float:
    return survival_time

func get_current_wave() -> int:
    return current_wave
