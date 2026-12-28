
extends SpringArm3D
class_name BoneshiftCamera

@export var target: Node3D
@export var follow_speed: float = 8.0
@export var camera_distance: float = 7.0
@export var camera_height: float = 3.5
@export var mouse_sensitivity: float = 0.003

var camera: Camera3D
var yaw: float = 0.0
var pitch: float = -0.25

func _ready() -> void:
    spring_length = camera_distance

    camera = Camera3D.new()
    camera.name = "Camera3D"
    add_child(camera)

    position.y = camera_height

func _process(delta: float) -> void:
    if not is_instance_valid(target):
        return

    global_position = global_position.lerp(
        target.global_position,
        clampf(follow_speed * delta, 0.0, 1.0)
    )

    rotation.y = yaw
    rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            yaw -= event.relative.x * mouse_sensitivity
            pitch -= event.relative.y * mouse_sensitivity
            pitch = clampf(pitch, -1.0, 0.3)

func set_camera_distance(value: float) -> void:
    camera_distance = clampf(value, 3.0, 12.0)
    spring_length = camera_distance

func set_camera_target(new_target: Node3D) -> void:
    target = new_target
