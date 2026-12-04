extends Control
## Pantalla de inicio: continuar, empezar, seleccionar nivel, opciones y controles.

@onready var main_buttons: VBoxContainer = %MainButtons
@onready var continue_button: Button = %ContinueButton
@onready var play_button: Button = %PlayButton
@onready var levels_button: Button = %LevelsButton
@onready var options_button: Button = %OptionsButton
@onready var controls_button: Button = %ControlsButton
@onready var quit_button: Button = %QuitButton
@onready var levels_panel: Control = %LevelsPanel
@onready var options_panel: Control = %OptionsPanel
@onready var controls_panel: Control = %ControlsPanel
@onready var level_grid: GridContainer = %LevelGrid
@onready var reset_button: Button = %ResetButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	Game.play_music("menu")

	continue_button.pressed.connect(func() -> void: Game.goto_level(Game.unlocked_level))
	play_button.pressed.connect(func() -> void: Game.goto_level(1))
	levels_button.pressed.connect(show_panel.bind(levels_panel))
	options_button.pressed.connect(show_panel.bind(options_panel))
	controls_button.pressed.connect(show_panel.bind(controls_panel))
	quit_button.pressed.connect(get_tree().quit)
	reset_button.pressed.connect(_on_reset_pressed)

	for back in find_children("BackButton", "Button", true, false):
		(back as Button).pressed.connect(show_panel.bind(null))

	# En la web no tiene sentido "Salir".
	quit_button.visible = not OS.has_feature("web")

	refresh()
	UISounds.connect_buttons(self)
	show_panel(null)


func refresh() -> void:
	continue_button.visible = Game.unlocked_level > 1
	continue_button.text = "Continuar (nivel %d)" % Game.unlocked_level
	play_button.text = "Empezar desde el inicio" if Game.unlocked_level > 1 else "Jugar"
	build_level_buttons()


func build_level_buttons() -> void:
	for child in level_grid.get_children():
		child.queue_free()

	for i in range(1, Game.level_count() + 1):
		var button: Button = Button.new()
		button.text = str(i)
		button.custom_minimum_size = Vector2(56, 48)
		if Game.has_secret(i):
			# Moneda secreta encontrada en este nivel.
			button.icon = preload("res://assets/sprites/objects/secret_coin.png")
			button.custom_minimum_size = Vector2(76, 48)
		button.disabled = i > Game.unlocked_level
		button.tooltip_text = "Bloqueado" if button.disabled else "Nivel %d" % i
		button.pressed.connect(Game.goto_level.bind(i))
		level_grid.add_child(button)

	UISounds.connect_buttons(level_grid)


func show_panel(panel: Control) -> void:
	main_buttons.visible = panel == null
	for p in [levels_panel, options_panel, controls_panel]:
		p.visible = p == panel

	if panel == null:
		(continue_button if continue_button.visible else play_button).grab_focus()
	else:
		var first: Control = panel.find_children("*", "BaseButton", true, false).front()
		if first != null:
			first.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not main_buttons.visible:
		show_panel(null)


func _on_reset_pressed() -> void:
	Game.reset_progress()
	refresh()
	reset_button.text = "Progreso borrado"
