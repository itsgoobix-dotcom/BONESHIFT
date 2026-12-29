
extends CanvasLayer
class_name BoneshiftMobileControls

var joystick_center := Vector2.ZERO
var joystick_input := Vector2.ZERO
var joystick_active := false
var joystick_radius := 75.0

var attack_button: Button
var jump_button: Button
var joystick_base: ColorRect
var joystick_knob: ColorRect


func _ready() -> void:
    add_to_group("mobile_controls")
    create_controls()
    connect_to_player()
    get_viewport().size_changed.connect(update_positions)
    update_positions()


func connect_to_player() -> void:
    var players := get_tree().get_nodes_in_group("player")

    if players.size() > 0:
        players[0].mobile_controls = self


func create_controls() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)

    joystick_base = ColorRect.new()
    joystick_base.color = Color(0.2, 0.16, 0.3, 0.65)
    joystick_base.size = Vector2(150, 150)
    joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(joystick_base)

    joystick_knob = ColorRect.new()
    joystick_knob.color = Color(0.65, 0.25, 1.0, 0.9)
    joystick_knob.size = Vector2(55, 55)
    joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(joystick_knob)

    attack_button = Button.new()
    attack_button.text = "ATTACK"
    attack_button.custom_minimum_size = Vector2(100, 100)
    root.add_child(attack_button)

    jump_button = Button.new()
    jump_button.text = "JUMP"
    jump_button.custom_minimum_size = Vector2(85, 85)
    root.add_child(jump_button)

    attack_button.button_down.connect(_attack_pressed)
    attack_button.button_up.connect(_attack_released)
    jump_button.button_down.connect(_jump_pressed)


func update_positions() -> void:
    var screen := get_viewport().get_visible_rect().size

    joystick_center = Vector2(105, screen.y - 115)
    joystick_base.position = joystick_center - joystick_base.size / 2
    joystick_knob.position = joystick_center - joystick_knob.size / 2

    attack_button.position = Vector2(screen.x - 125, screen.y - 145)
    jump_button.position = Vector2(screen.x - 105, screen.y - 260)


func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.distance_to(joystick_center) < joystick_radius * 1.5:
            joystick_active = true
            update_joystick(event.position)
        elif not event.pressed and joystick_active:
            joystick_active = false
            joystick_input = Vector2.ZERO
            reset_joystick()

    elif event is InputEventScreenDrag and joystick_active:
        update_joystick(event.position)


func update_joystick(position: Vector2) -> void:
    var offset := position - joystick_center
    joystick_input = offset.limit_length(joystick_radius) / joystick_radius
    joystick_knob.position = joystick_center + joystick_input * joystick_radius - joystick_knob.size / 2


func reset_joystick() -> void:
    joystick_knob.position = joystick_center - joystick_knob.size / 2


func _attack_pressed() -> void:
    Input.action_press("attack")


func _attack_released() -> void:
    Input.action_release("attack")


func _jump_pressed() -> void:
    Input.action_press("jump")
    Input.action_release("jump")
