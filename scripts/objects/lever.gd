extends Area2D
## Palanca: se activa al recibir el hechizo de gravedad.
## Cada impacto alterna su estado y llama a set_active() en sus objetivos
## (puentes, compuertas...).

@export var targets: Array[NodePath] = []
@export var starts_on: bool = false
## Si es true, la palanca solo puede usarse una vez.
@export var one_shot: bool = false

const OFF_REGION: Rect2 = Rect2(76, 57, 18, 18)
const ON_REGION: Rect2 = Rect2(114, 57, 18, 18)

@onready var sprite: Sprite2D = $Sprite2D

var is_on: bool = false
var used: bool = false


func _ready() -> void:
	is_on = starts_on
	update_sprite()


func apply_gravity_spell() -> void:
	if one_shot and used:
		return

	used = true
	is_on = not is_on
	Game.play_sfx("lever")
	FX.burst(global_position, FX.GOLD, 10, 70.0, Vector2.ZERO, 180.0, 0.35, Vector2(0, 120), 1.6)
	FX.shake(0.1)
	update_sprite()
	play_toggle_effect()
	notify_targets()


func notify_targets() -> void:
	for path: NodePath in targets:
		var target: Node = get_node_or_null(path)

		if target == null:
			push_warning("Lever: ruta inválida " + str(path))
			continue

		if target.has_method("set_active"):
			target.call("set_active", is_on)


func update_sprite() -> void:
	sprite.region_rect = ON_REGION if is_on else OFF_REGION

	if one_shot and used:
		sprite.modulate = Color(0.7, 0.7, 0.7, 1.0)


func play_toggle_effect() -> void:
	sprite.scale = Vector2(1.25, 1.25)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
