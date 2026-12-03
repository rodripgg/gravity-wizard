extends CanvasLayer
## Controles táctiles: botones de movimiento, salto, invertir gravedad y pausa.
## Tocar cualquier otra parte de la pantalla lanza el hechizo hacia ese punto.
## Se muestran en dispositivos táctiles y se ocultan si se usa un ratón real.

const MARGIN: float = 24.0

@onready var left_button: TouchScreenButton = $Left
@onready var right_button: TouchScreenButton = $Right
@onready var jump_button: TouchScreenButton = $Jump
@onready var flip_button: TouchScreenButton = $Flip
@onready var pause_button: TouchScreenButton = $Pause
@onready var buttons: Array[TouchScreenButton] = [left_button, right_button, jump_button, flip_button, pause_button]


const LABEL_SPACE: float = 26.0


func _ready() -> void:
	visible = Game.touch_mode
	add_caption(jump_button, "Saltar")
	add_caption(flip_button, "Invertir gravedad")
	layout()
	get_viewport().size_changed.connect(layout)


func layout() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var b: float = 128.0
	var y: float = size.y - b - MARGIN - LABEL_SPACE
	left_button.position = Vector2(MARGIN, y)
	right_button.position = Vector2(MARGIN * 2 + b, y)
	jump_button.position = Vector2(size.x - b - MARGIN, y)
	flip_button.position = Vector2(size.x - b * 2 - MARGIN * 2, y)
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
	label.position = Vector2(-36.0, 128.0)
	label.size = Vector2(200.0, LABEL_SPACE)
	label.add_theme_font_size_override("font_size", 17)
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
