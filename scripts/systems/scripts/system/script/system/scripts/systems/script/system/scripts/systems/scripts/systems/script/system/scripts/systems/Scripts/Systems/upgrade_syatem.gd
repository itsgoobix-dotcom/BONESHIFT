
extends Node
class_name UpgradeSystem

signal upgrade_choices_generated(choices: Array)
signal upgrade_selected(upgrade_id: String)

var upgrades: Array[Dictionary] = [
    {
        "id": "damage",
        "name": "Heavy Bones",
        "description": "Increase weapon damage by 20%",
        "rarity": "common",
        "stat": "damage",
        "value": 0.20
    },
    {
        "id": "speed",
        "name": "Swift Shadow",
        "description": "Increase movement speed by 15%",
        "rarity": "common",
        "stat": "speed",
        "value": 0.15
    },
    {
        "id": "health",
        "name": "Ancient Vitality",
        "description": "Increase maximum health by 25",
        "rarity": "common",
        "stat": "health",
        "value": 25.0
    },
    {
        "id": "attack_speed",
        "name": "Rapid Strikes",
        "description": "Attack 15% faster",
        "rarity": "rare",
        "stat": "attack_speed",
        "value": 0.15
    },
    {
        "id": "critical",
        "name": "Void Precision",
        "description": "Increase critical chance by 5%",
        "rarity": "rare",
        "stat": "critical_chance",
        "value": 0.05
    },
    {
        "id": "range",
        "name": "Extended Reach",
        "description": "Increase weapon range by 20%",
        "rarity": "epic",
        "stat": "range",
        "value": 0.20
    }
]

var selected_choices: Array[Dictionary] = []

func generate_choices(amount: int = 3) -> Array[Dictionary]:
    var pool := upgrades.duplicate(true)
    pool.shuffle()

    selected_choices.clear()

    var count := mini(amount, pool.size())

    for i in range(count):
        selected_choices.append(pool[i])

    upgrade_choices_generated.emit(selected_choices)
    return selected_choices.duplicate(true)

func apply_upgrade(upgrade_id: String, player: Node, weapon_system: Node) -> bool:
    if not is_instance_valid(player):
        return false

    for upgrade in selected_choices:
        if upgrade["id"] != upgrade_id:
            continue

        var stat: String = upgrade["stat"]
        var value: float = upgrade["value"]

        match stat:
            "damage":
                if is_instance_valid(weapon_system):
                    weapon_system.upgrade_weapon("damage", weapon_system.get_damage() * value)

            "speed":
                player.set("move_speed", player.get("move_speed") * (1.0 + value))

            "health":
                player.set("max_health", player.get("max_health") + value)

            "attack_speed":
                if is_instance_valid(weapon_system):
                    var stats: Dictionary = weapon_system.get_weapon_stats()
                    weapon_system.upgrade_weapon(
                        "attack_speed",
                        stats["attack_speed"] * value
                    )

            "critical_chance":
                if is_instance_valid(weapon_system):
                    var current := weapon_system.get_critical_chance()
                    weapon_system.upgrade_weapon(
                        "critical_chance",
                        minf(value + current, 1.0) - current
                    )

            "range":
                if is_instance_valid(weapon_system):
                    var stats: Dictionary = weapon_system.get_weapon_stats()
                    weapon_system.upgrade_weapon(
                        "range",
                        stats["range"] * value
                    )

        upgrade_selected.emit(upgrade_id)
        selected_choices.clear()
        return true

    return false
