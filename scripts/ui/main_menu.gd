extends Control
## Menú principal: Jugar, selección de nivel y salir.

const FIRST_LEVEL: String = "res://scenes/levels/Level01.tscn"
const LEVEL_PATH_FORMAT: String = "res://scenes/levels/Level%02d.tscn"
const MAX_LEVELS: int = 99

@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton
@onready var level_grid: GridContainer = %LevelGrid


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	build_level_buttons()
	play_button.grab_focus()


func build_level_buttons() -> void:
	for i in range(1, MAX_LEVELS + 1):
		var path: String = LEVEL_PATH_FORMAT % i

		if not ResourceLoader.exists(path):
			break

		var button: Button = Button.new()
		button.text = str(i)
		button.custom_minimum_size = Vector2(44, 36)
		button.pressed.connect(get_tree().change_scene_to_file.bind(path))
		level_grid.add_child(button)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(FIRST_LEVEL)


func _on_quit_pressed() -> void:
	get_tree().quit()
