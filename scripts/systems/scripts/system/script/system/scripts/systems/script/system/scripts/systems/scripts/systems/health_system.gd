
extends Node
class_name HealthSystem

signal health_changed(current_health: float, max_health: float)
signal damaged(amount: float)
signal healed(amount: float)
signal died

@export var max_health: float = 100.0
@export var starting_health: float = 100.0
@export var regeneration_rate: float = 0.0

var current_health: float
var is_dead: bool = false

func _ready() -> void:
    current_health = clampf(starting_health, 0.0, max_health)
    health_changed.emit(current_health, max_health)

func _process(delta: float) -> void:
    if is_dead or regeneration_rate <= 0.0:
        return

    if current_health < max_health:
        heal(regeneration_rate * delta)

func take_damage(amount: float) -> void:
    if is_dead or amount <= 0.0:
        return

    current_health = maxf(current_health - amount, 0.0)

    damaged.emit(amount)
    health_changed.emit(current_health, max_health)

    if current_health <= 0.0:
        die()

func heal(amount: float) -> void:
    if is_dead or amount <= 0.0:
        return

    var previous_health := current_health
    current_health = minf(current_health + amount, max_health)

    var actual_healing := current_health - previous_health

    if actual_healing > 0.0:
        healed.emit(actual_healing)
        health_changed.emit(current_health, max_health)

func increase_max_health(amount: float) -> void:
    if amount <= 0.0:
        return

    max_health += amount
    current_health = minf(current_health + amount, max_health)

    health_changed.emit(current_health, max_health)

func restore_full_health() -> void:
    if is_dead:
        return

    current_health = max_health
    health_changed.emit(current_health, max_health)

func revive(health_amount: float = 50.0) -> void:
    if not is_dead:
        return

    is_dead = false
    current_health = clampf(health_amount, 1.0, max_health)

    health_changed.emit(current_health, max_health)

func get_health_percentage() -> float:
    if max_health <= 0.0:
        return 0.0

    return current_health / max_health

func die() -> void:
    if is_dead:
        return

    is_dead = true
    current_health = 0.0

    died.emit()
    health_changed.emit(current_health, max_health)
