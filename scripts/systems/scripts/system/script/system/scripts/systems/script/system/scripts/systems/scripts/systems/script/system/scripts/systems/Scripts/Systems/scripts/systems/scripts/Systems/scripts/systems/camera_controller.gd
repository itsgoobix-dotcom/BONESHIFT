extends SpringArm3D
class_name BoneshiftCamera

@export var follow_speed: float = 6.0
@export var height_offset: float = 4.5
@export var camera_distance: float = 9.0

var target: Node3D


func _ready() -> void:
    spring_length = camera_distance
    rotation_degrees.x = -20.0

    var players := get_tree().get_nodes_in_group("player")
    if players.size() > 0:
        target = players[0]

    var camera := get_node_or_null("Camera3D") as Camera3D
    if camera:
        camera.current = true


func _process(delta: float) -> void:
    if not is_instance_valid(target):
        find_target()
        return

    var destination := target.global_position + Vector3(0, height_offset, 0)

    global_position = global_position.lerp(
        destination,
        clampf(follow_speed * delta, 0.0, 1.0)
    )


func find_target() -> void:
    var players := get_tree().get_nodes_in_group("player")

    if players.size() > 0:
        target = players[0]
