extends Control
## Pantalla final tras completar el último nivel.

const MAIN_MENU_PATH: String = "res://scenes/ui/MainMenu.tscn"

@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu_button.pressed.connect(_on_menu_pressed)
	menu_button.grab_focus()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
