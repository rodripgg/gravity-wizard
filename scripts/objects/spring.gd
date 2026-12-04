extends Area2D
## Resorte: lanza al jugador o a las cajas en la dirección "arriba" del resorte.
## Rótalo 180° para colocarlo en el techo (lanza hacia abajo).

@export var launch_speed: float = 560.0
@export var cooldown: float = 0.2

@onready var sprite: Sprite2D = $Sprite2D

var recent_bodies: Dictionary = {}


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not body.has_method("launch"):
		return

	# Tiempo de juego (no real): respeta pausas, hitstop y simulaciones aceleradas.
	var now: float = float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)

	if recent_bodies.has(body) and now - float(recent_bodies[body]) < cooldown:
		return

	recent_bodies[body] = now

	var direction: Vector2 = Vector2.UP.rotated(global_rotation)
	body.call("launch", direction * launch_speed)
	Game.play_sfx("spring")
	play_bounce_effect()
	FX.dust(global_position, direction, 0.8)
	FX.shake(0.15)


func play_bounce_effect() -> void:
	sprite.scale = Vector2(1.3, 0.6)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
