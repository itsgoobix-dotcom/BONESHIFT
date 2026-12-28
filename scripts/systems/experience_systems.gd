
extends Node
class_name ExperienceSystem

signal experience_changed(current_xp: int, required_xp: int)
signal level_up(new_level: int)
signal stat_points_changed(points: int)

@export var starting_xp_required: int = 100
@export var xp_growth: float = 1.35

var level: int = 1
var current_xp: int = 0
var required_xp: int = 100
var stat_points: int = 0

func _ready() -> void:
    required_xp = starting_xp_required
    experience_changed.emit(current_xp, required_xp)

func add_experience(amount: int) -> void:
    if amount <= 0:
        return

    current_xp += amount

    while current_xp >= required_xp:
        current_xp -= required_xp
        increase_level()

    experience_changed.emit(current_xp, required_xp)

func increase_level() -> void:
    level += 1
    stat_points += 1

    required_xp = int(ceil(required_xp * xp_growth))

    level_up.emit(level)
    stat_points_changed.emit(stat_points)

func spend_stat_point(stat_name: String, player: Node) -> bool:
    if stat_points <= 0:
        return false

    if not is_instance_valid(player):
        return false

    match stat_name:
        "health":
            if player.get("max_health") == null:
                return false
            player.max_health += 10.0
            player.health = minf(player.health + 10.0, player.max_health)

        "damage":
            if player.get("attack_damage") == null:
                return false
            player.attack_damage += 2.0

        "speed":
            if player.get("move_speed") == null:
                return false
            player.move_speed += 0.3

        _:
            return false

    stat_points -= 1
    stat_points_changed.emit(stat_points)
    return true

func get_level() -> int:
    return level

func get_current_xp() -> int:
    return current_xp

func get_required_xp() -> int:
    return required_xp

func get_stat_points() -> int:
    return stat_points
