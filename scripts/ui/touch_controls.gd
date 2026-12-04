extends CanvasLayer
## Controles táctiles: botones de movimiento, salto, invertir gravedad y pausa.
## Tocar cualquier otra parte de la pantalla lanza el hechizo hacia ese punto.
## Se muestran en dispositivos táctiles y se ocultan si se usa un ratón real.
##
## Cada botón tiene una "base" (sombra) y una cara que se hunde al pulsarlo.
## El área táctil no se mueve: solo se mueve la cara, así no hay parpadeos.

const MARGIN: float = 24.0
const LABEL_SPACE: float = 26.0
## Tamaño en pantalla de los botones grandes (las texturas miden 128 px).
const BUTTON_SIZE: float = 116.0
const SINK_DEPTH: float = 7.0
const BASE_DEPTH: float = 8.0

@onready var left_button: TouchScreenButton = $Left
@onready var right_button: TouchScreenButton = $Right
@onready var jump_button: TouchScreenButton = $Jump
@onready var flip_button: TouchScreenButton = $Flip
@onready var pause_button: TouchScreenButton = $Pause
@onready var pulse_button: TouchScreenButton = $Pulse
@onready var buttons: Array[TouchScreenButton] = [left_button, right_button, jump_button, flip_button, pulse_button, pause_button]

var faces: Dictionary = {}
var tweens: Dictionary = {}


func _ready() -> void:
	visible = Game.touch_mode
	for button in buttons:
		setup_button(button)
	add_caption(jump_button, "Saltar")
	add_caption(flip_button, "Invertir gravedad")
	add_caption(pulse_button, "Pulso")
	# El pulso solo aparece en los niveles en que ya se tiene.
	var scene: Node = get_parent()
	pulse_button.visible = scene != null and int(scene.get("level_number")) >= Game.PULSE_LEVEL
	if not pulse_button.visible:
		buttons.erase(pulse_button)
	layout()
	get_viewport().size_changed.connect(layout)


## Separa el dibujo del botón en base (sombra fija) y cara (se hunde).
func setup_button(button: TouchScreenButton) -> void:
	var tex: Texture2D = button.texture_normal
	button.self_modulate = Color(1, 1, 1, 0)  # el botón solo aporta el área táctil

	var base: Sprite2D = Sprite2D.new()
	base.texture = tex
	base.centered = false
	base.position = Vector2(0, BASE_DEPTH)
	base.modulate = Color(0.05, 0.0, 0.1, 0.55)
	button.add_child(base)

	var face: Sprite2D = Sprite2D.new()
	face.texture = tex
	face.centered = true
	face.position = tex.get_size() / 2.0
	button.add_child(face)
	faces[button] = face

	button.pressed.connect(_on_button_pressed.bind(button))
	button.released.connect(_on_button_released.bind(button))


func _on_button_pressed(button: TouchScreenButton) -> void:
	animate_face(button, true)
	Input.vibrate_handheld(12)


func _on_button_released(button: TouchScreenButton) -> void:
	animate_face(button, false)


func animate_face(button: TouchScreenButton, down: bool) -> void:
	var face: Sprite2D = faces.get(button)
	if face == null:
		return
	if tweens.has(button) and (tweens[button] as Tween).is_valid():
		(tweens[button] as Tween).kill()
	var center: Vector2 = button.texture_normal.get_size() / 2.0
	var t: Tween = create_tween().set_parallel(true)
	if down:
		t.tween_property(face, "position", center + Vector2(0, SINK_DEPTH), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(face, "scale", Vector2(0.94, 0.9), 0.05)
		t.tween_property(face, "modulate", Color(0.78, 0.72, 0.9), 0.05)
	else:
		t.tween_property(face, "position", center, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(face, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(face, "modulate", Color.WHITE, 0.12)
	tweens[button] = t


func layout() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var s: float = BUTTON_SIZE / 128.0
	var b: float = BUTTON_SIZE
	for button in [left_button, right_button, jump_button, flip_button, pulse_button]:
		button.scale = Vector2(s, s)

	var bottom_y: float = size.y - b - MARGIN - LABEL_SPACE * s
	left_button.position = Vector2(MARGIN, bottom_y)
	right_button.position = Vector2(MARGIN * 2 + b, bottom_y)
	# Columna derecha: invertir gravedad abajo y saltar justo encima.
	var right_x: float = size.x - b - MARGIN
	flip_button.position = Vector2(right_x, bottom_y)
	jump_button.position = Vector2(right_x, bottom_y - b - LABEL_SPACE * s - 12.0)
	# Pulso a la izquierda de Saltar.
	pulse_button.position = Vector2(right_x - b - MARGIN, jump_button.position.y)
	pause_button.position = Vector2(size.x - 96.0 - MARGIN, MARGIN)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		Game.touch_mode = true
		visible = true

		if event.pressed and not is_over_button(event.position):
			cast_toward(event.position)

	elif Game.is_real_mouse_event(event):
		if Game.touch_mode:
			Game.touch_mode = false
			visible = false


## Texto bajo un botón para que se entienda qué hace.
func add_caption(button: TouchScreenButton, text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-36.0, 128.0 + BASE_DEPTH * 0.5)
	label.size = Vector2(200.0, LABEL_SPACE)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 0.95, 1))
	label.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.2))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(label)


func is_over_button(screen_position: Vector2) -> bool:
	for button in buttons:
		var rect: Rect2 = Rect2(button.position, button.texture_normal.get_size() * button.scale).grow(12.0)
		if rect.has_point(screen_position):
			return true

	return false


func cast_toward(screen_position: Vector2) -> void:
	var player: Node = get_tree().current_scene.get_node_or_null("Player")

	if player == null or not player.has_method("touch_cast_at"):
		return

	var world_position: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_position
	player.call("touch_cast_at", world_position)
