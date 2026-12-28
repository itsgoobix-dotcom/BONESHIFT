
extends Node
class_name InventorySystem

signal inventory_changed
signal item_added(item_id: String, quantity: int)
signal item_removed(item_id: String, quantity: int)
signal inventory_full

@export var max_slots: int = 30
@export var max_stack_size: int = 99

var items: Dictionary = {}

func add_item(item_id: String, quantity: int = 1) -> bool:
    if item_id.is_empty() or quantity <= 0:
        return false

    var current_quantity: int = items.get(item_id, 0)
    var available_capacity := max_slots * max_stack_size
    var total_items := get_total_quantity()

    if total_items + quantity > available_capacity:
        inventory_full.emit()
        return false

    items[item_id] = current_quantity + quantity

    item_added.emit(item_id, quantity)
    inventory_changed.emit()

    return true

func remove_item(item_id: String, quantity: int = 1) -> bool:
    if quantity <= 0:
        return false

    if not items.has(item_id):
        return false

    var current_quantity: int = items[item_id]

    if current_quantity < quantity:
        return false

    current_quantity -= quantity

    if current_quantity <= 0:
        items.erase(item_id)
    else:
        items[item_id] = current_quantity

    item_removed.emit(item_id, quantity)
    inventory_changed.emit()

    return true

func has_item(item_id: String, quantity: int = 1) -> bool:
    return items.get(item_id, 0) >= quantity

func get_item_quantity(item_id: String) -> int:
    return items.get(item_id, 0)

func get_total_quantity() -> int:
    var total := 0

    for quantity in items.values():
        total += quantity

    return total

func get_unique_item_count() -> int:
    return items.size()

func clear_inventory() -> void:
    items.clear()
    inventory_changed.emit()

func get_inventory() -> Dictionary:
    return items.duplicate()
