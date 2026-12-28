
extends Node3D
class_name EnemySpawner

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 18.0
@export var spawn_interval: float = 4.0
@export var max_enemies: int = 12

var player: Node3D
var spawn_timer: float = 0.0
var active_enemies: Array[Node3D] = []


func _ready() -> void:
    find_player()
    spawn_timer = 2.0


func _process(delta: float) -> void:
    spawn_timer -= delta

    if spawn_timer <= 0.0:
        spawn_timer = spawn_interval
        spawn_enemy()


func find_player() -> void:
    var players := get_tree().get_nodes_in_group("player")

    if players.size() > 0:
        player = players[0]


func spawn_enemy() -> void:
    if not is_instance_valid(player):
        find_player()

    if not is_instance_valid(player):
        return

    if enemy_scene == null:
        push_warning("EnemySpawner: No enemy scene assigned")
        return

    clean_enemy_list()

    if active_enemies.size() >= max_enemies:
        return

    var enemy := enemy_scene.instantiate() as Node3D

    if enemy == null:
        return

    var angle := randf_range(0.0, TAU)
    var distance := randf_range(spawn_radius * 0.7, spawn_radius)

    var offset := Vector3(
        cos(angle) * distance,
        0.0,
        sin(angle) * distance
    )

    get_parent().add_child(enemy)
    enemy.global_position = player.global_position + offset

    active_enemies.append(enemy)

    if enemy.has_signal("died"):
        enemy.died.connect(_on_enemy_died)


func _on_enemy_died(enemy: Node3D) -> void:
    active_enemies.erase(enemy)


func clean_enemy_list() -> void:
    active_enemies = active_enemies.filter(
        func(enemy): return is_instance_valid(enemy)
    )
