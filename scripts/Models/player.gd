extends CharacterBody3D
class_name BoneshiftPlayer

# PLAYER STATS
@export var move_speed: float = 6.0
@export var jump_force: float = 7.0
@export var gravity: float = 20.0

@export var max_health: float = 100.0
@export var health: float = 100.0
@export var attack_damage: float = 15.0

# MODEL
var visual_root: Node3D

var bone_material: StandardMaterial3D
var armor_material: StandardMaterial3D
var purple_material: StandardMaterial3D
var dark_material: StandardMaterial3D


func _ready() -> void:
    add_to_group("player")

    health = max_health

    create_materials()
    create_player_model()


func _physics_process(delta: float) -> void:
    handle_movement(delta)


func handle_movement(delta: float) -> void:
    var input_dir := Vector2.ZERO

    input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    input_dir.y = Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")

    var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()

    if direction.length() > 0.0:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_force

    move_and_slide()


func create_materials() -> void:
    bone_material = StandardMaterial3D.new()
    bone_material.albedo_color = Color(0.82, 0.79, 0.69)

    armor_material = StandardMaterial3D.new()
    armor_material.albedo_color = Color(0.12, 0.10, 0.17)
    armor_material.metallic = 0.65
    armor_material.roughness = 0.35

    purple_material = StandardMaterial3D.new()
    purple_material.albedo_color = Color(0.55, 0.12, 1.0)
    purple_material.emission_enabled = true
    purple_material.emission = Color(0.55, 0.08, 1.0)
    purple_material.emission_energy_multiplier = 2.5

    dark_material = StandardMaterial3D.new()
    dark_material.albedo_color = Color(0.025, 0.02, 0.04)


func create_player_model() -> void:
    visual_root = Node3D.new()
    visual_root.name = "PlayerVisual"
    add_child(visual_root)

    # LEGS
    add_box("LeftLeg", Vector3(0.3, 0.75, 0.3), Vector3(-0.2, 0.55, 0), bone_material)
    add_box("RightLeg", Vector3(0.3, 0.75, 0.3), Vector3(0.2, 0.55, 0), bone_material)

    # BOOTS
    add_box("LeftBoot", Vector3(0.4, 0.22, 0.55), Vector3(-0.2, 0.12, -0.08), armor_material)
    add_box("RightBoot", Vector3(0.4, 0.22, 0.55), Vector3(0.2, 0.12, -0.08), armor_material)

    # TORSO
    add_box("ChestArmor", Vector3(0.9, 0.85, 0.45), Vector3(0, 1.35, 0), armor_material)
    add_box("ChestBone", Vector3(0.5, 0.6, 0.48), Vector3(0, 1.35, -0.03), bone_material)

    # SHOULDERS
    add_box("LeftShoulder", Vector3(0.35, 0.35, 0.4), Vector3(-0.58, 1.65, 0), armor_material)
    add_box("RightShoulder", Vector3(0.35, 0.35, 0.4), Vector3(0.58, 1.65, 0), armor_material)

    # ARMS
    add_box("LeftArm", Vector3(0.25, 0.7, 0.25), Vector3(-0.58, 1.15, 0), bone_material)
    add_box("RightArm", Vector3(0.25, 0.7, 0.25), Vector3(0.58, 1.15, 0), bone_material)

    # HANDS
    add_box("LeftHand", Vector3(0.28, 0.25, 0.28), Vector3(-0.58, 0.78, 0), bone_material)
    add_box("RightHand", Vector3(0.28, 0.25, 0.28), Vector3(0.58, 0.78, 0), bone_material)

    # HEAD
    add_box("Skull", Vector3(0.65, 0.65, 0.6), Vector3(0, 2.05, 0), bone_material)
    add_box("Jaw", Vector3(0.42, 0.2, 0.48), Vector3(0, 1.78, -0.03), bone_material)

    # EYES
    add_box("LeftEye", Vector3(0.13, 0.13, 0.06), Vector3(-0.16, 2.12, -0.31), purple_material)
    add_box("RightEye", Vector3(0.13, 0.13, 0.06), Vector3(0.16, 2.12, -0.31), purple_material)

    # HELMET
    add_box("HelmetTop", Vector3(0.78, 0.18, 0.7), Vector3(0, 2.42, 0), armor_material)

    # CHEST CORE
    add_box("PurpleCore", Vector3(0.2, 0.2, 0.08), Vector3(0, 1.48, -0.27), purple_material)

    # WEAPON
    add_box("WeaponHandle", Vector3(0.12, 0.65, 0.12), Vector3(0.85, 1.15, 0), dark_material)
    add_box("WeaponBlade", Vector3(0.16, 0.9, 0.12), Vector3(0.85, 1.85, 0), purple_material)


func add_box(
    part_name: String,
    dimensions: Vector3,
    part_position: Vector3,
    material: Material
) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name

    var mesh := BoxMesh.new()
    mesh.size = dimensions

    mesh_instance.mesh = mesh
    mesh_instance.position = part_position
    mesh_instance.material_override = material

    visual_root.add_child(mesh_instance)


func take_damage(amount: float) -> void:
    health = maxf(health - amount, 0.0)

    if health <= 0.0:
        die()


func heal(amount: float) -> void:
    health = minf(health + amount, max_health)


func die() -> void:
    print("Player defeated")
