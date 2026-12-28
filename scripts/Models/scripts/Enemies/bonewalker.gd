
extends CharacterBody3D
class_name BonewalkerEnemy

@export var health: float = 60.0
@export var movement_speed: float = 2.8
@export var detection_range: float = 14.0
@export var attack_range: float = 1.8
@export var attack_damage: float = 10.0
@export var attack_cooldown: float = 1.4
@export var gravity: float = 15.0

var player: Node3D
var attack_timer: float = 0.0
var is_dead: bool = false

func _ready() -> void:
    find_player()

func _physics_process(delta: float) -> void:
    if is_dead:
        return

    attack_timer = maxf(attack_timer - delta, 0.0)

    if not is_on_floor():
        velocity.y -= gravity * delta

    if not is_instance_valid(player):
        find_player()
        velocity.x = move_toward(velocity.x, 0.0, movement_speed)
        velocity.z = move_toward(velocity.z, 0.0, movement_speed)
        move_and_slide()
        return

    var distance := global_position.distance_to(player.global_position)

    if distance <= detection_range:
        if distance > attack_range:
            chase_player(delta)
        else:
            stop_moving()
            attack_player()
    else:
        stop_moving()

    move_and_slide()

func find_player() -> void:
    player = get_tree().get_first_node_in_group("player") as Node3D

func chase_player(delta: float) -> void:
    var direction := player.global_position - global_position
    direction.y = 0.0
    direction = direction.normalized()

    velocity.x = direction.x * movement_speed
    velocity.z = direction.z * movement_speed

    if direction.length() > 0.01:
        look_at(global_position + direction, Vector3.UP)

func stop_moving() -> void:
    velocity.x = 0.0
    velocity.z = 0.0

func attack_player() -> void:
    if attack_timer > 0.0:
        return

    attack_timer = attack_cooldown

    if player.has_method("take_damage"):
        player.take_damage(attack_damage)

func take_damage(amount: float) -> void:
    if is_dead:
        return

    health -= amount

    if health <= 0.0:
        die()

func die() -> void:
    is_dead = true
    velocity = Vector3.ZERO
    queue_free()
