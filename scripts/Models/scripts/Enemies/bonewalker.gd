extends CharacterBody3D
class_name BonewalkerEnemy

signal died(enemy: BonewalkerEnemy)

@export var max_health: float = 50.0
@export var move_speed: float = 3.0
@export var attack_damage: float = 10.0
@export var attack_range: float = 1.8
@export var attack_cooldown: float = 1.5
@export var gravity: float = 20.0

var health: float
var player: Node3D
var attack_timer: float = 0.0
var is_dead: bool = false


func _ready() -> void:
    health = max_health
    add_to_group("enemies")
    find_player()


func _physics_process(delta: float) -> void:
    if is_dead:
        return

    if not is_instance_valid(player):
        find_player()

    if not is_instance_valid(player):
        apply_gravity(delta)
        move_and_slide()
        return

    attack_timer = maxf(attack_timer - delta, 0.0)

    var distance := global_position.distance_to(player.global_position)

    if distance > attack_range:
        chase_player(delta)
    else:
        velocity.x = 0.0
        velocity.z = 0.0
        attack_player()

    apply_gravity(delta)
    move_and_slide()


func find_player() -> void:
    var players := get_tree().get_nodes_in_group("player")

    if players.size() > 0:
        player = players[0]


func chase_player(delta: float) -> void:
    var direction := player.global_position - global_position
    direction.y = 0.0
    direction = direction.normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed

    if direction.length() > 0.01:
        look_at(
            Vector3(player.global_position.x, global_position.y, player.global_position.z),
            Vector3.UP
        )


func attack_player() -> void:
    if attack_timer > 0.0:
        return

    if player.has_method("take_damage"):
        player.take_damage(attack_damage)

    attack_timer = attack_cooldown


func apply_gravity(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0


func take_damage(amount: float) -> void:
    if is_dead:
        return

    health = maxf(health - amount, 0.0)

    if health <= 0.0:
        die()


func die() -> void:
    if is_dead:
        return

    is_dead = true
    died.emit(self)
    queue_free()
