
extends Node
class_name SaveSystem

signal save_completed
signal load_completed
signal save_failed

const SAVE_PATH := "user://boneshift_save.json"

func save_game(
    player: Node,
    experience: Node,
    inventory: Node,
    coins: int
) -> void:
    if not is_instance_valid(player):
        save_failed.emit()
        return

    var save_data := {
        "version": 1,
        "player": {
            "position": [
                player.global_position.x,
                player.global_position.y,
                player.global_position.z
            ],
            "health": player.get("health"),
            "max_health": player.get("max_health"),
            "move_speed": player.get("move_speed")
        },
        "experience": {
            "level": experience.get("level") if is_instance_valid(experience) else 1,
            "current_xp": experience.get("current_xp") if is_instance_valid(experience) else 0,
            "required_xp": experience.get("required_xp") if is_instance_valid(experience) else 100,
            "stat_points": experience.get("stat_points") if is_instance_valid(experience) else 0
        },
        "coins": coins,
        "inventory": inventory.get_inventory() if is_instance_valid(inventory) else {}
    }

    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

    if file == null:
        save_failed.emit()
        return

    file.store_string(JSON.stringify(save_data, "\t"))
    file.close()

    save_completed.emit()

func load_game(
    player: Node,
    experience: Node,
    inventory: Node
) -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        return {}

    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

    if file == null:
        return {}

    var parsed = JSON.parse_string(file.get_as_text())
    file.close()

    if typeof(parsed) != TYPE_DICTIONARY:
        return {}

    var data: Dictionary = parsed

    if is_instance_valid(player):
        var player_data: Dictionary = data.get("player", {})
        var pos: Array = player_data.get("position", [])

        if pos.size() == 3:
            player.global_position = Vector3(
                float(pos[0]),
                float(pos[1]),
                float(pos[2])
            )

        if player_data.has("health"):
            player.set("health", player_data["health"])

        if player_data.has("max_health"):
            player.set("max_health", player_data["max_health"])

        if player_data.has("move_speed"):
            player.set("move_speed", player_data["move_speed"])

    if is_instance_valid(experience):
        var xp_data: Dictionary = data.get("experience", {})
        experience.set("level", xp_data.get("level", 1))
        experience.set("current_xp", xp_data.get("current_xp", 0))
        experience.set("required_xp", xp_data.get("required_xp", 100))
        experience.set("stat_points", xp_data.get("stat_points", 0))

    if is_instance_valid(inventory):
        var saved_items: Dictionary = data.get("inventory", {})
        inventory.items = saved_items.duplicate()

    load_completed.emit()
    return data

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(
            ProjectSettings.globalize_path(SAVE_PATH)
        )
