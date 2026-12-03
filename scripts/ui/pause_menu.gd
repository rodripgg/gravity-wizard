extends CanvasLayer
## Menú de pausa: Esc / P / Start del mando / botón táctil de pausa.
## También pausa automáticamente si la ventana o la pestaña pierde el foco.

@onready var root: Control = $Root
@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	resume_button.pressed.connect(close)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(Game.goto_main_menu)
	UISounds.connect_buttons(self)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if root.visible:
			close()
		else:
			open()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not root.visible and is_inside_tree():
		open()


func open() -> void:
	var player: Node = get_tree().current_scene.get_node_or_null("Player")
	if player != null and player.get("is_dead"):
		return

	get_tree().paused = true
	root.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	resume_button.grab_focus()


func close() -> void:
	get_tree().paused = false
	root.visible = false

	if not Game.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
