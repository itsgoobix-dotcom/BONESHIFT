
extends Node
class_name BoneshiftInputSetup

func _ready() -> void:
    create_action("move_forward", KEY_W)
    create_action("move_backward", KEY_S)
    create_action("move_left", KEY_A)
    create_action("move_right", KEY_D)
    create_action("jump", KEY_SPACE)


func create_action(action_name: String, key: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)

    var event := InputEventKey.new()
    event.physical_keycode = key

    InputMap.action_add_event(action_name, event)
