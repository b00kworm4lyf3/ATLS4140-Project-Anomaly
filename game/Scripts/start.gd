extends Control

const GAME_SCENE := "uid://dvkyrx60i17ek"

@onready var start_button: Button = $Menu/StartButton

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    start_button.pressed.connect(_on_start_pressed)
    start_button.grab_focus()

func _on_start_pressed() -> void:
    get_tree().change_scene_to_file(GAME_SCENE)