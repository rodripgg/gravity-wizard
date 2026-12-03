extends Control
## Pantalla de título: fondo, logo y un aviso para empezar que cambia según el
## dispositivo (teclado, mando o pantalla táctil).

const ACCEPT_DELAY: float = 0.5

@onready var logo: TextureRect = $Logo
@onready var prompt: Label = $Prompt
@onready var fade: ColorRect = $Fade

var started: bool = false
var accept_time: float = 0.0
var logo_base_y: float = 0.0
var time: float = 0.0


func _ready() -> void:
	get_tree().paused = false
	Game.play_music("menu")
	logo_base_y = logo.position.y
	update_prompt(null)

	fade.color.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_property(fade, "color:a", 0.0, 0.8)


func _process(delta: float) -> void:
	time += delta
	accept_time += delta
	logo.position.y = logo_base_y + sin(time * 1.3) * 6.0
	prompt.modulate.a = 0.55 + 0.45 * sin(time * 3.0)


func _input(event: InputEvent) -> void:
	if started:
		return

	update_prompt(event)

	var pressed: bool = (
		(event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
		or (event is InputEventJoypadButton and event.pressed)
	)

	if pressed and accept_time >= ACCEPT_DELAY:
		get_viewport().set_input_as_handled()
		start()


func update_prompt(event: InputEvent) -> void:
	if event is InputEventScreenTouch or (event == null and Game.touch_mode):
		prompt.text = "Toca la pantalla para empezar"
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion \
			or (event == null and not Input.get_connected_joypads().is_empty()):
		prompt.text = "Pulsa START para empezar"
	elif event is InputEventKey or (event is InputEventMouseButton and Game.is_real_mouse_event(event)) or event == null:
		prompt.text = "Pulsa cualquier tecla para empezar"


func start() -> void:
	started = true
	# Pantalla completa y horizontal en dispositivos táctiles (necesita la pulsación).
	Game.request_fullscreen()
	Game.play_sfx("ui", 0.0)
	var tween: Tween = create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.45)
	tween.tween_callback(Game.goto_main_menu)
