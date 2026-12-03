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


func _ready() -> void:
	visible = Game.touch_mode
	layout()
	get_viewport().size_changed.connect(layout)


func layout() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var b: float = 128.0
	left_button.position = Vector2(MARGIN, size.y - b - MARGIN)
	right_button.position = Vector2(MARGIN * 2 + b, size.y - b - MARGIN)
	jump_button.position = Vector2(size.x - b - MARGIN, size.y - b - MARGIN)
	flip_button.position = Vector2(size.x - b * 2 - MARGIN * 2, size.y - b - MARGIN)
	pause_button.position = Vector2(size.x - 96.0 - MARGIN, MARGIN)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		Game.touch_mode = true
		visible = true

		if event.pressed and not is_over_button(event.position):
			cast_toward(event.position)

	elif (event is InputEventMouseButton or event is InputEventMouseMotion) and event.device != InputEvent.DEVICE_ID_EMULATION:
		if Game.touch_mode:
			Game.touch_mode = false
			visible = false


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
