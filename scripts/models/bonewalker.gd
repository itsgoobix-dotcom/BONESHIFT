
extends CharacterBody3D
class_name BonewalkerEnemy

signal died(enemy: BonewalkerEnemy)

@export var max_health := 60.0
@export var move_speed := 2.5
@export var attack_damage := 8.0
@export var attack_range := 1.5
@export var attack_cooldown := 1.2

var health := 60.0
var gravity := 20.0
var attack_timer := 0.0
var player: Node3D


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	find_player()


func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)

	if not is_instance_valid(player):
		find_player()

	if is_instance_valid(player):
		var direction := player.global_position - global_position
		direction.y = 0.0

		if direction.length() > attack_range:
			direction = direction.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
		else:
			velocity.x = 0.0
			velocity.z = 0.0
			attack_player()

	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()


func find_player() -> void:
	var players := get_tree().get_nodes_in_group("player")

	if players.size() > 0:
		player = players[0]


func attack_player() -> void:
	if attack_timer > 0.0:
		return

	attack_timer = attack_cooldown

	if player.has_method("take_damage"):
		player.take_damage(attack_damage)


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return

	health -= amount

	if health <= 0.0:
		die()


func die() -> void:
	died.emit(self)
	queue_free()
