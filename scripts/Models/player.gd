
extends CharacterBody3D

signal health_changed(current_health: float, maximum_health: float)
signal died

@export var max_health := 100.0
@export var health := 100.0
@export var attack_damage := 25.0
@export var move_speed := 6.0
@export var jump_force := 8.0
@export var attack_range := 3.0
@export var attack_cooldown := 0.5

var gravity := 20.0
var mobile_controls: Node
var attack_timer := 0.0
var is_dead := false


func _ready() -> void:
	add_to_group("player")
	health = max_health
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	attack_timer = maxf(attack_timer - delta, 0.0)

	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y = Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")

	if is_instance_valid(mobile_controls):
		input_dir += mobile_controls.joystick_input

	input_dir = input_dir.limit_length(1.0)

	var direction := Vector3(input_dir.x, 0.0, input_dir.y)
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_force

	move_and_slide()

	if Input.is_action_pressed("attack") and attack_timer <= 0.0:
		attack()


func attack() -> void:
	attack_timer = attack_cooldown

	var closest_enemy: Node3D = null
	var closest_distance := attack_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue

		var distance := global_position.distance_to(enemy.global_position)

		if distance <= closest_distance:
			closest_distance = distance
			closest_enemy = enemy

	if closest_enemy != null and closest_enemy.has_method("take_damage"):
		closest_enemy.take_damage(attack_damage)


func take_damage(amount: float) -> void:
	if is_dead:
		return

	health = clampf(health - amount, 0.0, max_health)
	health_changed.emit(health, max_health)

	if health <= 0.0:
		is_dead = true
		velocity = Vector3.ZERO
		died.emit()
		set_physics_process(false)
		print("Player defeated")


func heal(amount: float) -> void:
	if is_dead:
		return

	health = clampf(health + amount, 0.0, max_health)
	health_changed.emit(health, max_health)
