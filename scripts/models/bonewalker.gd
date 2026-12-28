
extends Node3D
class_name Bonewalker

## BONESHiFT - Procedural Bonewalker Model
## Godot 4.x

@export var bone_color := Color("#e8ddbd")
@export var socket_color := Color("#211b27")
@export var eye_color := Color("#a65cff")
@export var model_scale := 1.0

var bone_mat: StandardMaterial3D
var socket_mat: StandardMaterial3D
var eye_mat: StandardMaterial3D


func _ready() -> void:
    create_materials()
    generate_model()


func create_materials() -> void:
    bone_mat = StandardMaterial3D.new()
    bone_mat.albedo_color = bone_color
    bone_mat.roughness = 1.0

    socket_mat = StandardMaterial3D.new()
    socket_mat.albedo_color = socket_color
    socket_mat.roughness = 1.0

    eye_mat = StandardMaterial3D.new()
    eye_mat.albedo_color = eye_color
    eye_mat.emission_enabled = true
    eye_mat.emission = eye_color
    eye_mat.emission_energy_multiplier = 1.5


func add_box(
    part_name: String,
    pos: Vector3,
    dimensions: Vector3,
    material: Material
) -> MeshInstance3D:

    var part := MeshInstance3D.new()
    part.name = part_name

    var mesh := BoxMesh.new()
    mesh.size = dimensions

    part.mesh = mesh
    part.position = pos * model_scale
    part.material_override = material

    add_child(part)
    return part


func add_sphere(
    part_name: String,
    pos: Vector3,
    radius: float,
    material: Material,
    dimensions: Vector3 = Vector3.ONE
) -> MeshInstance3D:

    var part := MeshInstance3D.new()
    part.name = part_name

    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 8
    mesh.rings = 4

    part.mesh = mesh
    part.position = pos * model_scale
    part.scale = dimensions
    part.material_override = material

    add_child(part)
    return part


func add_bone(
    part_name: String,
    start: Vector3,
    finish: Vector3,
    radius: float
) -> MeshInstance3D:

    var direction := finish - start

    var part := MeshInstance3D.new()
    part.name = part_name

    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = direction.length()
    mesh.radial_segments = 6

    part.mesh = mesh
    part.position = ((start + finish) * 0.5) * model_scale
    part.quaternion = Quaternion(
        Vector3.UP,
        direction.normalized()
    )
    part.scale = Vector3.ONE * model_scale
    part.material_override = bone_mat

    add_child(part)
    return part


func generate_model() -> void:

    # HEAD AND SKULL
    add_sphere(
        "Skull",
        Vector3(0, 1.95, 0),
        0.42,
        bone_mat,
        Vector3(1.0, 1.05, 0.85)
    )

    # EYE SOCKETS
    add_sphere(
        "Left_Eye_Socket",
        Vector3(-0.19, 2.0, -0.31),
        0.13,
        socket_mat
    )

    add_sphere(
        "Right_Eye_Socket",
        Vector3(0.19, 2.0, -0.31),
        0.13,
        socket_mat
    )

    # GLOWING EYES
    add_sphere(
        "Left_Glowing_Eye",
        Vector3(-0.19, 2.0, -0.405),
        0.055,
        eye_mat
    )

    add_sphere(
        "Right_Glowing_Eye",
        Vector3(0.19, 2.0, -0.405),
        0.055,
        eye_mat
    )

    # NOSE CAVITY
    add_box(
        "Nose_Cavity",
        Vector3(0, 1.85, -0.36),
        Vector3(0.09, 0.13, 0.04),
        socket_mat
    )

    # LOWER JAW
    add_box(
        "Jaw",
        Vector3(0, 1.66, -0.03),
        Vector3(0.48, 0.16, 0.48),
        bone_mat
    )

    # TEETH
    for i in range(6):
        var x := -0.18 + float(i) * 0.072

        add_box(
            "Tooth_" + str(i),
            Vector3(x, 1.77, -0.25),
            Vector3(0.055, 0.09, 0.07),
            bone_mat
        )

    # SPINE
    add_bone(
        "Spine",
        Vector3(0, 1.55, 0),
        Vector3(0, 1.12, 0),
        0.09
    )

    # RIB CAGE
    for i in range(5):
        var y := 1.52 - float(i) * 0.10

        add_bone(
            "Left_Rib_" + str(i),
            Vector3(0, y, 0),
            Vector3(-0.29, y - 0.08, -0.03),
            0.035
        )

        add_bone(
            "Right_Rib_" + str(i),
            Vector3(0, y, 0),
            Vector3(0.29, y - 0.08, -0.03),
            0.035
        )

    # PELVIS
    add_box(
        "Pelvis",
        Vector3(0, 1.02, 0),
        Vector3(0.55, 0.2, 0.34),
        bone_mat
    )

    # ARMS AND HANDS
    for side in [-1, 1]:
        var x := float(side)

        add_sphere(
            "Shoulder_" + str(side),
            Vector3(x * 0.38, 1.48, 0),
            0.12,
            bone_mat
        )

        add_bone(
            "Upper_Arm_" + str(side),
            Vector3(x * 0.38, 1.45, 0),
            Vector3(x * 0.48, 1.15, 0),
            0.065
        )

        add_sphere(
            "Elbow_" + str(side),
            Vector3(x * 0.48, 1.15, 0),
            0.075,
            bone_mat
        )

        add_bone(
            "Lower_Arm_" + str(side),
            Vector3(x * 0.48, 1.15, 0),
            Vector3(x * 0.5, 0.88, -0.02),
            0.055
        )

        add_sphere(
            "Hand_" + str(side),
            Vector3(x * 0.5, 0.82, -0.02),
            0.09,
            bone_mat
        )

    # LEGS AND FEET
    for side in [-1, 1]:
        var x := float(side)

        add_bone(
            "Upper_Leg_" + str(side),
            Vector3(x * 0.17, 0.95, 0),
            Vector3(x * 0.2, 0.53, 0),
            0.085
        )

        add_sphere(
            "Knee_" + str(side),
            Vector3(x * 0.2, 0.53, 0),
            0.085,
            bone_mat
        )

        add_bone(
            "Lower_Leg_" + str(side),
            Vector3(x * 0.2, 0.53, 0),
            Vector3(x * 0.2, 0.12, 0),
            0.06
        )

        add_box(
            "Foot_" + str(side),
            Vector3(x * 0.2, 0.07, -0.1),
            Vector3(0.18, 0.12, 0.32),
            bone_mat
        )
