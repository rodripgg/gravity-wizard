extends Control
## Pantalla final tras completar el último nivel.

const MAIN_MENU_PATH: String = "res://scenes/ui/MainMenu.tscn"

@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu_button.pressed.connect(_on_menu_pressed)
	menu_button.grab_focus()
	Game.play_music("menu")
	UISounds.connect_buttons(self)


func _on_menu_pressed() -> void:
	Game.goto_main_menu()
