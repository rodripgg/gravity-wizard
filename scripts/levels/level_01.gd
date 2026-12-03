extends Node2D
## Script común a todos los niveles.
## - Ajusta los límites de la cámara usando CameraBounds/TopLeft y BottomRight.
## - Mata al jugador si sale de los límites del nivel (caída al vacío).
## - Muestra el nombre del nivel al empezar.
## - Añade el menú de pausa (Esc) y los controles táctiles, y pone la música.
## - R reinicia el nivel.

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

@onready var top_left: Marker2D = $CameraBounds/TopLeft
@onready var bottom_right: Marker2D = $CameraBounds/BottomRight

var bounds: Rect2


func _ready() -> void:
	apply_camera_limits()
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

	camera.limit_left = int(bounds.position.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_right = int(bounds.end.x)
	camera.limit_bottom = int(bounds.end.y)

	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0

	camera.reset_smoothing()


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
