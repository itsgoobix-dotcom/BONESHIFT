
extends Node
class_name CombatSystem

signal attack_performed(target: Node, damage: float)
signal critical_hit(target: Node, damage: float)

@export var base_damage: float = 20.0
@export var critical_chance: float = 0.15
@export var critical_multiplier: float = 2.0
@export var attack_range: float = 3.0
@export var attack_cooldown: float = 0.5

var can_attack: bool = true

func attack(attacker: Node3D, direction: Vector3) -> void:
    if not can_attack:
        return

    if not is_instance_valid(attacker):
        return

    can_attack = false

    var space := attacker.get_world_3d().direct_space_state
    var origin := attacker.global_position + Vector3.UP
    var end := origin + direction.normalized() * attack_range

    var query := PhysicsRayQueryParameters3D.create(origin, end)
    query.exclude = [attacker.get_rid()]

    var result := space.intersect_ray(query)

    if not result.is_empty():
        var target := result["collider"] as Node

        if is_instance_valid(target) and target.has_method("take_damage"):
            var damage := base_damage

            if randf() < critical_chance:
                damage *= critical_multiplier
                critical_hit.emit(target, damage)

            target.take_damage(damage)
            attack_performed.emit(target, damage)

    await get_tree().create_timer(attack_cooldown).timeout
    can_attack = true

func calculate_damage(multiplier: float = 1.0) -> float:
    return base_damage * multiplier

func set_base_damage(value: float) -> void:
    base_damage = maxf(value, 0.0)

func set_critical_chance(value: float) -> void:
    critical_chance = clampf(value, 0.0, 1.0)
