
extends CharacterBody3D
class_name BoneshiftPlayer

@export var move_speed: float = 6.0
@export var jump_force: float = 5.0
@export var gravity: float = 15.0

@export var armor_color := Color("#292633")
@export var metal_color := Color("#51485f")
@export var eye_color := Color("#a020f0")
@export var bone_color := Color("#ded2b5")

var model: Node3D
var body: Node3D
var visual_parts: Array[MeshInstance3D] = []

func _ready() -> void:
    create_player_model()

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

    var input := Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_backward"
    )

    var direction := Vector3(input.x, 0, input.y)
    direction = direction.normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_force

    move_and_slide()

    if direction.length() > 0.1:
        model.rotation.y = lerp_angle(
            model.rotation.y,
            atan2(-direction.x, -direction.z),
            delta * 10.0
        )

func create_player_model() -> void:
    model = Node3D.new()
    model.name = "PlayerVisual"
    add_child(model)

    body = Node3D.new()
    body.name = "Body"
    model.add_child(body)

    create_torso()
    create_head()
    create_arms()
    create_legs()
    create_weapon()

func make_material(color: Color, metallic := false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = 0.65 if metallic else 0.0
    material.roughness = 0.55
    return material

func add_box(
    part_name: String,
    position: Vector3,
    size: Vector3,
    color: Color
) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name

    var mesh := BoxMesh.new()
    mesh.size = size

    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.material_override = make_material(color, true)

    body.add_child(mesh_instance)
    visual_parts.append(mesh_instance)

    return mesh_instance

func add_sphere(
    part_name: String,
    position: Vector3,
    size: Vector3,
    color: Color
) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name

    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0

    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.scale = size
    mesh_instance.material_override = make_material(color)

    body.add_child(mesh_instance)
    visual_parts.append(mesh_instance)

    return mesh_instance

func create_torso() -> void:
    add_box("ChestArmor", Vector3(0, 1.35, 0), Vector3(0.75, 0.8, 0.4), armor_color)
    add_box("ChestPlate", Vector3(0, 1.4, -0.22), Vector3(0.55, 0.5, 0.12), metal_color)
    add_box("Belt", Vector3(0, 0.92, 0), Vector3(0.7, 0.16, 0.42), metal_color)

    add_box("PurpleCore", Vector3(0, 1.4, -0.3), Vector3(0.12, 0.12, 0.05), eye_color)

    add_box("BackArmor", Vector3(0, 1.4, 0.25), Vector3(0.65, 0.7, 0.15), armor_color)

func create_head() -> void:
    add_sphere("Helmet", Vector3(0, 2.05, 0), Vector3(0.55, 0.6, 0.5), armor_color)

    add_box("HelmetFront", Vector3(0, 2.02, -0.23), Vector3(0.42, 0.22, 0.08), metal_color)

    add_box("LeftEye", Vector3(-0.12, 2.08, -0.29), Vector3(0.1, 0.07, 0.04), eye_color)
    add_box("RightEye", Vector3(0.12, 2.08, -0.29), Vector3(0.1, 0.07, 0.04), eye_color)

    add_box("Jaw", Vector3(0, 1.82, -0.23), Vector3(0.3, 0.12, 0.15), bone_color)

func create_arms() -> void:
    add_box("LeftShoulder", Vector3(-0.48, 1.65, 0), Vector3(0.3, 0.3, 0.35), metal_color)
    add_box("RightShoulder", Vector3(0.48, 1.65, 0), Vector3(0.3, 0.3, 0.35), metal_color)

    add_box("LeftArm", Vector3(-0.52, 1.25, 0), Vector3(0.22, 0.55, 0.25), armor_color)
    add_box("RightArm", Vector3(0.52, 1.25, 0), Vector3(0.22, 0.55, 0.25), armor_color)

    add_box("LeftHand", Vector3(-0.52, 0.92, -0.02), Vector3(0.2, 0.18, 0.2), bone_color)
    add_box("RightHand", Vector3(0.52, 0.92, -0.02), Vector3(0.2, 0.18, 0.2), bone_color)

func create_legs() -> void:
    add_box("LeftLeg", Vector3(-0.2, 0.48, 0), Vector3(0.28, 0.75, 0.3), armor_color)
    add_box("RightLeg", Vector3(0.2, 0.48, 0), Vector3(0.28, 0.75, 0.3), armor_color)

    add_box("LeftBoot", Vector3(-0.2, 0.08, -0.08), Vector3(0.32, 0.18, 0.48), metal_color)
    add_box("RightBoot", Vector3(0.2, 0.08, -0.08), Vector3(0.32, 0.18, 0.48), metal_color)

func create_weapon() -> void:
    add_box("WeaponHandle", Vector3(0.65, 0.85, -0.05), Vector3(0.08, 0.55, 0.08), bone_color)
    add_box("WeaponBlade", Vector3(0.65, 1.2, -0.05), Vector3(0.12, 0.65, 0.08), metal_color)
    add_box("WeaponGlow", Vector3(0.65, 1.2, -0.1), Vector3(0.04, 0.45, 0.03), eye_color)
