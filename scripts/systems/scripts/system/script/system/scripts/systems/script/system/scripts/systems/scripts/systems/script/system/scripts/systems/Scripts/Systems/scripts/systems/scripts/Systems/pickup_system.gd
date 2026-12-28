
extends Area3D
class_name PickupSystem

signal pickup_collected(pickup_type: String, amount: int)
signal item_collected(item_id: String)

@export var pickup_range: float = 2.5
@export var currency_system: Node
@export var experience_system: Node
@export var inventory_system: Node

var nearby_pickups: Array[Area3D] = []

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
    if body is Area3D:
        return

    if body.is_in_group("pickup"):
        collect_pickup(body)

func _on_body_exited(body: Node3D) -> void:
    if body is Area3D:
        return

    if body.is_in_group("pickup"):
        nearby_pickups.erase(body)

func collect_pickup(pickup: Node3D) -> void:
    if not is_instance_valid(pickup):
        return

    var pickup_type: String = pickup.get_meta("pickup_type", "")
    var amount: int = pickup.get_meta("amount", 1)

    match pickup_type:
        "coin":
            if is_instance_valid(currency_system):
                currency_system.add_coins(amount)

        "xp":
            if is_instance_valid(experience_system):
                experience_system.add_experience(amount)

        "item":
            var item_id: String = pickup.get_meta("item_id", "")
            if is_instance_valid(inventory_system):
                if not inventory_system.add_item(item_id, amount):
                    return
            item_collected.emit(item_id)

        _:
            return

    pickup_collected.emit(pickup_type, amount)
    pickup.queue_free()
