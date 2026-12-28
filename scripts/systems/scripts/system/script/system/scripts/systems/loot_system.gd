
extends Node
class_name LootSystem

signal coins_dropped(amount: int, position: Vector3)
signal xp_dropped(amount: int, position: Vector3)
signal item_dropped(item_id: String, position: Vector3)

@export var base_coin_min: int = 2
@export var base_coin_max: int = 8

@export var base_xp_min: int = 10
@export var base_xp_max: int = 25

@export var item_drop_chance: float = 0.12

var random := RandomNumberGenerator.new()

var possible_items: Array[String] = [
    "bone_fragment",
    "cursed_shard",
    "ancient_coin",
    "shadow_crystal"
]

func _ready() -> void:
    random.randomize()

func generate_enemy_loot(position: Vector3, enemy_level: int = 1) -> void:
    enemy_level = maxi(enemy_level, 1)

    var coin_amount := random.randi_range(
        base_coin_min,
        base_coin_max
    ) * enemy_level

    var xp_amount := random.randi_range(
        base_xp_min,
        base_xp_max
    ) * enemy_level

    coins_dropped.emit(coin_amount, position)
    xp_dropped.emit(xp_amount, position)

    if random.randf() <= item_drop_chance:
        var item_id := possible_items.pick_random()
        item_dropped.emit(item_id, position)

func set_item_drop_chance(value: float) -> void:
    item_drop_chance = clampf(value, 0.0, 1.0)

func add_possible_item(item_id: String) -> void:
    if not possible_items.has(item_id):
        possible_items.append(item_id)
