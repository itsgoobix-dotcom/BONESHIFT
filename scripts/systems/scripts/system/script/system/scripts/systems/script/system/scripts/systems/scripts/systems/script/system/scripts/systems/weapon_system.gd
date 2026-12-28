
extends Node
class_name WeaponSystem

signal weapon_changed(weapon_name: String)
signal weapon_upgraded(stat_name: String, new_value: float)

var weapons: Dictionary = {
    "bone_blade": {
        "name": "Bone Blade",
        "damage": 20.0,
        "attack_speed": 1.0,
        "critical_chance": 0.10,
        "range": 3.0
    },
    "void_scythe": {
        "name": "Void Scythe",
        "damage": 35.0,
        "attack_speed": 0.7,
        "critical_chance": 0.20,
        "range": 4.5
    },
    "grave_hammer": {
        "name": "Grave Hammer",
        "damage": 55.0,
        "attack_speed": 0.45,
        "critical_chance": 0.08,
        "range": 3.5
    }
}

var equipped_weapon: String = "bone_blade"

func _ready() -> void:
    weapon_changed.emit(equipped_weapon)

func equip_weapon(weapon_id: String) -> bool:
    if not weapons.has(weapon_id):
        return false

    equipped_weapon = weapon_id
    weapon_changed.emit(equipped_weapon)
    return true

func get_weapon_stats() -> Dictionary:
    return weapons[equipped_weapon].duplicate(true)

func upgrade_weapon(stat_name: String, amount: float) -> bool:
    if amount <= 0.0:
        return false

    var stats: Dictionary = weapons[equipped_weapon]

    if not stats.has(stat_name):
        return false

    stats[stat_name] += amount
    weapon_upgraded.emit(stat_name, stats[stat_name])

    return true

func get_damage() -> float:
    return weapons[equipped_weapon]["damage"]

func get_attack_speed() -> float:
    return weapons[equipped_weapon]["attack_speed"]

func get_critical_chance() -> float:
    return weapons[equipped_weapon]["critical_chance"]

func get_weapon_range() -> float:
    return weapons[equipped_weapon]["range"]

func add_weapon(weapon_id: String, stats: Dictionary) -> void:
    if weapon_id.is_empty() or weapons.has(weapon_id):
        return

    weapons[weapon_id] = stats.duplicate(true)
