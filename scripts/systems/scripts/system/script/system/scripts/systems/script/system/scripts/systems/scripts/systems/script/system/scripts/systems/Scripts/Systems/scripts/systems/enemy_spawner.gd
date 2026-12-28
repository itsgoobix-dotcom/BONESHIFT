
extends Node3D
class_name EnemySpawner

signal enemy_spawned(enemy: Node3D)
signal spawn_limit_reached

@export var player: Node3D
@export var spawn_radius: float = 18.0
@export var minimum_distance: float = 10.0
@export var maximum_enemies: int = 25
@export var spawn_interval: float = 2.0

@export var enemy_scenes: Array[PackedScene] = []

var active_enemies: Array[Node3D] = []
var spawn_timer: float = 0.0
var spawning_enabled: bool = true

func _process(delta: float) -> void:
    if not spawning_enabled:
        return

    if not is_instance_valid(player):
        return

    spawn_timer -= delta

    if spawn_timer <= 0.0:
        spawn_timer = spawn_interval
        spawn_enemy()

func spawn_enemy() -> void:
    clean_enemy_list()

    if active_enemies.size() >= maximum_enemies:
        spawn_limit_reached.emit()
        return

    if enemy_scenes.is_empty():
        push_warning("EnemySpawner: No enemy scenes assigned")
        return

    var scene := enemy_scenes.pick_random()
    var enemy := scene.instantiate() as Node3D

    if enemy == null:
        return

    var angle := randf_range(0.0, TAU)
    var distance := randf_range(minimum_distance, spawn_radius)

    var offset := Vector3(
        cos(angle) * distance,
        0.0,
        sin(angle) * distance
    )

    get_parent().add_child(enemy)
    enemy.global_position = player.global_position + offset

    active_enemies.append(enemy)
    enemy.tree_exited.connect(on_enemy_removed.bind(enemy))

    enemy_spawned.emit(enemy)

func on_enemy_removed(enemy: Node3D) -> void:
    active_enemies.erase(enemy)

func clean_enemy_list() -> void:
    active_enemies = active_enemies.filter(
        func(enemy): return is_instance_valid(enemy)
    )

func set_spawning_enabled(enabled: bool) -> void:
    spawning_enabled = enabled

func clear_all_enemies() -> void:
    for enemy in active_enemies:
        if is_instance_valid(enemy):
            enemy.queue_free()

    active_enemies.clear()
