extends Area2D
## Moneda secreta (una por nivel, opcional). Se guarda en el progreso.
## Regla del "constructor de secretos": el archimago que las escondió vivía del
## revés, así que siempre están en sitios a los que solo se llega mirando (y
## caminando) por el techo, o tras rodeos que el camino principal no pide.

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Sprite2D = $Glow

var collected: bool = false
var time: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var level: int = int(get_tree().current_scene.get("level_number"))
	if Game.has_secret(level):
		# Ya encontrada en otra partida: se ve como un "fantasma".
		sprite.modulate = Color(1, 1, 1, 0.4)
		glow.visible = false


func _process(delta: float) -> void:
	if collected:
		return
	time += delta
	# Gira como una moneda (escala horizontal).
	sprite.scale.x = abs(cos(time * 2.5)) * 0.8 + 0.2
	sprite.position.y = sin(time * 3.0) * 1.5


func _on_body_entered(body: Node) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	var level: int = int(get_tree().current_scene.get("level_number"))
	Game.collect_secret(level)
	Game.play_sfx("collect", 0.0)
	FX.burst(global_position, FX.GOLD, 22, 120.0, Vector2.ZERO, 180.0, 0.6, Vector2.ZERO, 2.2)
	FX.burst(global_position, Color(1, 1, 1), 10, 70.0, Vector2.ZERO, 180.0, 0.4, Vector2.ZERO, 1.6)
	FX.float_text(global_position, "¡Moneda secreta!", FX.GOLD)
	FX.shake(0.2)
	var hud: Node = get_tree().current_scene.get_node_or_null("SecretHUD")
	if hud != null and hud.has_method("refresh"):
		hud.call("refresh", true)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(2.0, 2.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_property(glow, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)
