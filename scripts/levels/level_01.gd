extends Node2D
## Script común a todos los niveles.
## - Ajusta los límites de la cámara usando CameraBounds/TopLeft y BottomRight.
## - Mata al jugador si sale de los límites del nivel (caída al vacío).
## - Muestra el nombre del nivel al empezar.
## - Añade el menú de pausa (Esc) y los controles táctiles, y pone la música.
## - R reinicia el nivel (desde el último punto de control, si hay uno).
## - Rellena con terreno el margen exterior del nivel (la cámara puede asomarse a él).
## - Restaura el estado del punto de control y muestra el indicador de la moneda secreta.

const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/ui/PauseMenu.tscn")
const TOUCH_CONTROLS_SCENE: PackedScene = preload("res://scenes/ui/TouchControls.tscn")

@export var level_number: int = 0
@export var level_title: String = ""
## Texto de ayuda que aparece unos segundos en la parte inferior de la pantalla.
@export_multiline var level_hint: String = ""
## Margen (en píxeles) fuera de los límites de cámara antes de matar al jugador.
@export var out_of_bounds_margin: float = 96.0

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D

@onready var platforms: TileMapLayer = get_node_or_null("TileMapLayer")
@onready var top_left: Marker2D = $CameraBounds/TopLeft
@onready var bottom_right: Marker2D = $CameraBounds/BottomRight

var bounds: Rect2

## Tiles de margen que se rellenan alrededor del nivel.
const BORDER_TILES: int = 10
const BORDER_ATLAS: Vector2i = Vector2i(2, 6)


func _ready() -> void:
	apply_camera_limits()
	fill_border()
	restore_checkpoint()
	build_secret_hud()
	show_level_title()
	add_child(TOUCH_CONTROLS_SCENE.instantiate())
	add_child(PAUSE_MENU_SCENE.instantiate())
	Game.play_music("level")


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return


func _physics_process(_delta: float) -> void:
	check_out_of_bounds()


func apply_camera_limits() -> void:
	# Se usan min/max para que el orden de los marcadores no importe.
	var a: Vector2 = top_left.global_position
	var b: Vector2 = bottom_right.global_position
	bounds = Rect2(Vector2(min(a.x, b.x), min(a.y, b.y)), (a - b).abs())

	if camera.has_method("setup_bounds"):
		camera.call("setup_bounds", bounds)
	else:
		camera.limit_left = int(bounds.position.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_right = int(bounds.end.x)
		camera.limit_bottom = int(bounds.end.y)

	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0

	camera.reset_smoothing()


## Rellena de terreno el exterior del nivel para que la cámara, al asomarse
## fuera de los límites, muestre tierra y no el vacío.
func fill_border() -> void:
	if platforms == null:
		return
	var t: float = 18.0
	var x0: int = int(floor(bounds.position.x / t))
	var y0: int = int(floor(bounds.position.y / t))
	var x1: int = int(ceil(bounds.end.x / t)) - 1
	var y1: int = int(ceil(bounds.end.y / t)) - 1
	for y in range(y0 - BORDER_TILES, y1 + BORDER_TILES + 1):
		for x in range(x0 - BORDER_TILES, x1 + BORDER_TILES + 1):
			if x >= x0 and x <= x1 and y >= y0 and y <= y1:
				continue
			var cell: Vector2i = Vector2i(x, y)
			if platforms.get_cell_source_id(cell) == -1:
				platforms.set_cell(cell, 0, BORDER_ATLAS)


func restore_checkpoint() -> void:
	var cp: Dictionary = Game.checkpoint
	if cp.is_empty() or int(cp.get("level", -1)) != level_number:
		Game.clear_checkpoint()
		return
	player.call("apply_checkpoint", cp)
	camera.reset_smoothing()
	for path: String in cp["collected"]:
		var node: Node = get_node_or_null(path)
		if node != null and node.has_method("restore_collected"):
			node.call("restore_collected")
	Game.level_collected.assign(cp["collected"])
	for c in get_tree().get_nodes_in_group("checkpoints"):
		if (c as Node2D).global_position.distance_to(cp["position"]) < 24.0:
			c.call("set_active", true)


## Indicador de la moneda secreta (solo si el nivel tiene una).
func build_secret_hud() -> void:
	if find_child("SecretCoin", true, false) == null:
		return
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "SecretHUD"
	layer.layer = 50
	layer.set_script(preload("res://scripts/ui/secret_hud.gd"))
	add_child(layer)


func check_out_of_bounds() -> void:
	if player == null or not is_instance_valid(player):
		return

	if player.get("is_dead"):
		return

	if not bounds.grow(out_of_bounds_margin).has_point(player.global_position):
		player.call("die", player.global_position)


func show_level_title() -> void:
	if level_title.is_empty() and level_number <= 0:
		return

	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)

	var label: Label = Label.new()
	label.text = ("Nivel %d\n" % level_number if level_number > 0 else "") + level_title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 40)
	label.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.25))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(label)

	var tween: Tween = create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(label, "modulate:a", 0.0, 0.8)

	if level_hint.is_empty():
		tween.tween_callback(layer.queue_free)
		return

	var hint: Label = Label.new()
	hint.text = touch_hint(level_hint) if Game.touch_mode else level_hint
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if Game.touch_mode:
		# Arriba, para no tapar los botones táctiles.
		hint.set_anchors_preset(Control.PRESET_TOP_WIDE)
		hint.offset_top = 70
		hint.offset_bottom = 130
		hint.offset_left = 140
		hint.offset_right = -140
	else:
		hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		hint.offset_top = -90
		hint.offset_bottom = -30
		hint.offset_left = 40
		hint.offset_right = -40
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.25))
	hint.add_theme_constant_override("outline_size", 8)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hint)

	var hint_tween: Tween = create_tween()
	hint_tween.tween_interval(6.0)
	hint_tween.tween_property(hint, "modulate:a", 0.0, 1.0)
	hint_tween.tween_callback(layer.queue_free)


func touch_hint(text: String) -> String:
	return text.replace("Clic izquierdo", "Toca la pantalla").replace("clic izquierdo", "toca la pantalla").replace("Clic derecho", "Botón de invertir")
