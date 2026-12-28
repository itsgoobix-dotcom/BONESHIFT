
extends Node3D
class_name WaveManager

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)
signal enemies_remaining_changed(amount: int)

@export var enemy_scene: PackedScene
@export var player: Node3D
@export var spawn_points: Array[Marker3D] = []

@export var starting_enemies: int = 5
@export var enemies_per_wave: int = 3
@export var break_duration: float = 8.0
@export var spawn_interval: float = 0.8

var current_wave: int = 0
var enemies_alive: int = 0
var enemies_to_spawn: int = 0
var spawning: bool = false

func _ready() -> void:
    start_next_wave()

func start_next_wave() -> void:
    current_wave += 1
    enemies_to_spawn = starting_enemies + ((current_wave - 1) * enemies_per_wave)
    spawning = true

    wave_started.emit(current_wave)

    spawn_wave()

func spawn_wave() -> void:
    while enemies_to_spawn > 0 and spawning:
        spawn_enemy()
        enemies_to_spawn -= 1
        await get_tree().create_timer(spawn_interval).timeout

    spawning = false
    check_wave_completion()

func spawn_enemy() -> void:
    if enemy_scene == null:
        push_warning("WaveManager: No enemy scene assigned")
        spawning = false
        return

    if spawn_points.is_empty():
        push_warning("WaveManager: No spawn points assigned")
        spawning = false
        return

    var enemy := enemy_scene.instantiate()
    var spawn_point := spawn_points.pick_random()

    add_child(enemy)
    enemy.global_position = spawn_point.global_position

    enemies_alive += 1
    enemies_remaining_changed.emit(enemies_alive)

    if enemy.has_signal("died"):
        enemy.died.connect(on_enemy_died)
    else:
        enemy.tree_exited.connect(on_enemy_removed)

func on_enemy_died() -> void:
    enemies_alive = maxi(enemies_alive - 1, 0)
    enemies_remaining_changed.emit(enemies_alive)
    check_wave_completion()

func on_enemy_removed() -> void:
    enemies_alive = maxi(enemies_alive - 1, 0)
    enemies_remaining_changed.emit(enemies_alive)
    check_wave_completion()

func check_wave_completion() -> void:
    if spawning or enemies_to_spawn > 0 or enemies_alive > 0:
        return

    wave_completed.emit(current_wave)
    await get_tree().create_timer(break_duration).timeout

    if is_inside_tree():
        start_next_wave()
